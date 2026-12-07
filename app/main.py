import os
try:
    import torch
    torch.set_num_threads(2)
except Exception:
    pass

from fastapi import FastAPI, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.gzip import GZipMiddleware
from fastapi.responses import JSONResponse, RedirectResponse
from fastapi.staticfiles import StaticFiles
from contextlib import asynccontextmanager
from sqlalchemy import inspect
import logging

from app.core.config import get_settings
from app.core.database import test_database_connections, engine_ops, engine_analytics
from app.api.v1 import reports, admin, users, auth, voice, security, assistant, notifications, buildings
from app.api.v1.assistant import warmup_rag_pipeline

# Import models to register with SQLAlchemy (but don't use them directly)
from app.models import user, building, report, attachment, report_message, report_status_history

settings = get_settings()

logging.basicConfig(
    level=logging.DEBUG if settings.DEBUG else logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


# الجداول اللي لازم تكون موجودة. لو واحد ناقص، السيرفر بيفشل بسرعة
# بدل ما يشتغل ويطلع أخطاء غامضة وقت أول request.
REQUIRED_OPS_TABLES = (
    ("dbo", "Building"),
    ("dbo", "User"),
    ("dbo", "Report"),
    ("dbo", "Attachment"),
    ("dbo", "ReportMessage"),
    ("dbo", "ReportStatusHistory"),
    ("dbo", "Notification"),
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Handle application startup and shutdown events"""
    logger.info(f"Starting {settings.APP_NAME} in {settings.ENVIRONMENT} environment")

    try:
        # 1) الاتصال بقواعد البيانات
        test_database_connections()
        logger.info("✓ All database connections verified")

        # 2) الـ schema ملك سكربت SQL — مش التطبيق.
        #    مفيش create_all ولا migrations هنا (عشان الـ workers مايتخانقوش
        #    على نفس الجداول، وعشان مفيش DDL بيحصل وقت التشغيل).
        import app.models  # noqa: F401  (تسجيل الـ mappers)

        ops_inspector = inspect(engine_ops)
        missing = [
            f"{schema}.{table}"
            for schema, table in REQUIRED_OPS_TABLES
            if not ops_inspector.has_table(table, schema=schema)
        ]
        if missing:
            raise RuntimeError(
                "Database schema is not ready. Missing tables: "
                + ", ".join(missing)
                + ". Run database/scripts/hti_schema_ops.sql against the operations "
                  "database first (see DEPLOY.md)."
            )
        logger.info(f"✓ Schema verified ({len(REQUIRED_OPS_TABLES)} tables)")

        # 3) التحليلات اختيارية: لو مش موجودة بنحذّر بس ومش بنفشل
        if engine_analytics is not None:
            try:
                if not inspect(engine_analytics).has_table("Fact_Reports", schema="hot"):
                    logger.warning(
                        "⚠ Analytics tables missing (hot.Fact_Reports) — "
                        "dashboard/ETL will be empty until hti_schema_analytics.sql is applied"
                    )
            except Exception as exc:  # noqa: BLE001
                logger.warning(f"⚠ Could not verify analytics schema: {exc}")

    except Exception as e:
        logger.critical(f"✗ Database startup check failed: {e}", exc_info=True)
        # RuntimeError (مش SystemExit) عشان uvicorn يوقف العملية برسالة واضحة
        raise RuntimeError("Database startup check failed — see logs above") from e

    logger.info("Warming up RAG pipeline (embeddings + FAISS index)...")
    await warmup_rag_pipeline()
    logger.info("✓ RAG pipeline ready")

    yield

    logger.info("Shutting down application...")
    engine_ops.dispose()

app = FastAPI(
    title=settings.APP_NAME,
    version=settings.API_VERSION,
    description="HTI Campus Reporting System - Two Database Architecture",
    lifespan=lifespan,
    docs_url="/api/docs",
    redoc_url="/api/redoc"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_origin_regex=r"https?://.*",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.add_middleware(GZipMiddleware, minimum_size=1000)

@app.get("/")
async def root():
    return RedirectResponse(url="/api/docs")

@app.get("/health", status_code=status.HTTP_200_OK)
async def health_check():
    return {
        "status": "healthy",
        "service": settings.APP_NAME,
        "version": settings.API_VERSION,
        "databases": {
            "operations": "connected",
            "analytics": "connected" if settings.SQLALCHEMY_DATABASE_URI_ANALYTICS else "not configured"
        }
    }


# Mount local storage for attachments
os.makedirs(settings.ABSOLUTE_STORAGE_PATH, exist_ok=True)
app.mount("/local_storage", StaticFiles(directory=settings.ABSOLUTE_STORAGE_PATH), name="local_storage")

# Register routers
app.include_router(
    reports.router,
    prefix="/api/v1/reports",
    tags=["Reports"]
)

app.include_router(
    admin.router,
    prefix="/api/v1/admin",
    tags=["Admin Dashboard"]
)
app.include_router(
    users.router,
    prefix=f"/api/v1/users",
    tags=["Users"]
)


app.include_router(
    auth.router,
    prefix=f"/api/v1/auth",
    tags=["Auth"]
)

app.include_router(
    voice.router,
    prefix=f"/api/v1/voice",
    tags=["Voice"]
)

app.include_router(
    security.router,
    prefix="/api/v1/security",
    tags=["Security"],
)
app.include_router(assistant.router, prefix="/api/v1/assistant", tags=["Assistant"])
app.include_router(buildings.router, prefix="/api/v1/buildings", tags=["Buildings"])
app.include_router(notifications.router, prefix="/api/v1/notifications", tags=["Notifications"])

@app.exception_handler(Exception)
async def global_exception_handler(request, exc):
    logger.error(f"Unhandled exception: {str(exc)}", exc_info=True)
    origin = request.headers.get("origin", "")
    headers = {
        "Access-Control-Allow-Origin": origin if origin else "*",
        "Access-Control-Allow-Credentials": "true",
        "Access-Control-Allow-Methods": "*",
        "Access-Control-Allow-Headers": "*",
    }
    return JSONResponse(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        content={
            "detail": "Internal server error",
            "message": str(exc) if settings.DEBUG else "An unexpected error occurred"
        },
        headers=headers,
    )

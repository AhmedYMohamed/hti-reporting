import asyncio
import logging
import os
import sys
from typing import List

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, Field

from app.api.v1.auth import get_current_user
from app.models.user import User

logger = logging.getLogger(__name__)

router = APIRouter()


def find_rag_dir() -> str:
    curr = os.path.abspath(__file__)
    for _ in range(6):
        curr = os.path.dirname(curr)
        candidate = os.path.join(curr, "RAG_pipeline")
        if os.path.isdir(candidate):
            return candidate

    cwd_candidate = os.path.join(os.getcwd(), "RAG_pipeline")
    if os.path.isdir(cwd_candidate):
        return cwd_candidate

    for kp in ["/app/RAG_pipeline", "/home/site/wwwroot/RAG_pipeline", os.getcwd()]:
        if os.path.isdir(kp) and (
            os.path.exists(os.path.join(kp, "faiss_index"))
            or os.path.exists(os.path.join(kp, "Regulations"))
        ):
            return kp

    raise FileNotFoundError("مجلد RAG_pipeline غير موجود في المسار المحدد.")


_rag_pipeline = None


def get_rag_instance():
    global _rag_pipeline
    if _rag_pipeline is None:
        rag_dir = find_rag_dir()
        index_dir = os.getenv("RAG_INDEX_PATH") or os.path.join(rag_dir, "faiss_index")
        if not os.path.isdir(index_dir) or not os.listdir(index_dir):
            return None

        logger.info(f"Initializing RAG DataPipeline from {rag_dir}...")
        if rag_dir not in sys.path:
            sys.path.insert(0, rag_dir)

        orig_cwd = os.getcwd()
        try:
            os.chdir(rag_dir)
            from Data_Indexing.pipeline_DataLoad import DataPipeline

            docs_path = os.getenv("RAG_DOCS_PATH") or os.path.join(rag_dir, "Regulations")
            _rag_pipeline = DataPipeline(pdf_path=docs_path, verbose=False)
            logger.info("✓ RAG DataPipeline initialized successfully.")
        finally:
            os.chdir(orig_cwd)
    return _rag_pipeline


async def warmup_rag_pipeline():
    try:
        await asyncio.to_thread(get_rag_instance)
    except Exception as e:
        logger.warning(f"RAG warmup skipped or failed: {e}")


class ChatRequest(BaseModel):
    query: str = Field(..., min_length=1, description="السؤال حول لائحة المعهد")


class ChatResponse(BaseModel):
    answer: str
    sources: List[str] = []


@router.post("/chat", response_model=ChatResponse)
async def university_assistant_query(
    request: ChatRequest,
    current_user: User = Depends(get_current_user),
):
    if current_user.role not in ("student", "security", "admin"):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="غير مصرح")

    try:
        rag = await asyncio.to_thread(get_rag_instance)
        if rag is None:
            return ChatResponse(
                answer="اللائحة مش متاحة على النظام دلوقتي — تواصل مع شؤون الطلاب",
                sources=[],
            )
        result = await asyncio.to_thread(rag.query, request.query)
        if isinstance(result, dict):
            return ChatResponse(
                answer=result.get("answer", ""),
                sources=result.get("sources", []),
            )
        return ChatResponse(answer=str(result), sources=[])
    except Exception as e:
        logger.error(f"Assistant query failed: {e}", exc_info=True)
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="المساعد مش متاح دلوقتي، جرّب تاني",
        )

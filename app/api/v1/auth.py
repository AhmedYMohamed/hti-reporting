from datetime import timedelta
from typing import Optional

from starlette.concurrency import run_in_threadpool
from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.database import get_db_ops
from app.core.security import create_access_token, verify_token
from app.models.user import User
from app.schemas.user import SecurityCreate, UserCreate, UserResponse
from app.services.blob_service import BlobStorageService
from app.services.user_service import UserService

settings = get_settings()
router = APIRouter()

oauth2_scheme = OAuth2PasswordBearer(
    tokenUrl=f"/api/{settings.API_VERSION}/auth/login"
)


def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: Session = Depends(get_db_ops),
) -> User:
    payload = verify_token(token)
    if not payload:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Could not validate credentials",
            headers={"WWW-Authenticate": "Bearer"},
        )

    user_id: Optional[str] = payload.get("sub")
    if user_id is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token payload",
        )

    user = UserService.get_by_id(db, user_id=user_id)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found",
        )

    return user


@router.post("/register", status_code=status.HTTP_201_CREATED)
async def register_student(
    universityId: str = Form(...),
    password: str = Form(...),
    email: Optional[str] = Form(None),
    phoneNumber: Optional[str] = Form(None),
    department: Optional[str] = Form(None),
    cardImage: UploadFile = File(...),
    db: Session = Depends(get_db_ops),
):
    """
    Student self-registration with mandatory university ID card image.
    Account is created with accountStatus='pending' until approved by admin/security.
    """
    if not cardImage or not cardImage.filename:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="صورة كارنيه الجامعة مطلوبة",
        )

    content = await cardImage.read()
    if not content:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="ملف صورة الكارنيه فاضي")

    blob = BlobStorageService()
    card_url = await run_in_threadpool(
        blob.upload_file,
        content,
        cardImage.filename or "card.jpg",
        cardImage.content_type or "application/octet-stream",
        "university_cards",
    )
    if not card_url:
        raise HTTPException(status_code=500, detail="فشل رفع صورة الكارنيه، حاول تاني")
    user_in = UserCreate(
        universityId=universityId,
        password=password,
        email=email if email else None,
        phoneNumber=phoneNumber if phoneNumber else None,
        department=department if department else None,
    )
    user = UserService.create_user(db, user_in, university_card_url=card_url)
    return {
        "message": "حسابك في انتظار موافقة الإدارة",
        "userId": user.userId,
        "accountStatus": user.accountStatus,
    }


@router.post("/register/security", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
def register_security(
    user_in: SecurityCreate,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    """Admin-only: create an active security team member or supervisor."""
    if current_user.role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized. Admin privileges required.",
        )
    return UserService.create_security_user(db, user_in)


@router.post("/login")
def login_access_token(
    form_data: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db_ops),
):
    """
    OAuth2 compatible token login using universityId or email.
    """
    user = UserService.authenticate(db, login_id=form_data.username, password=form_data.password)

    if user.accountStatus == "pending":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"code": "ACCOUNT_PENDING", "message": "حسابك لسه في انتظار موافقة الإدارة"},
        )
    if user.accountStatus == "rejected":
        reason = user.rejectionReason or "لم يتم ذكر سبب"
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"code": "ACCOUNT_REJECTED", "message": f"تم رفض حسابك: {reason}"},
        )
    if not user.isActive:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"code": "ACCOUNT_DISABLED", "message": "الحساب معطّل"},
        )

    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        data={
            "sub": user.userId,
            "role": user.role,
            "team": user.team,
            "isTeamSupervisor": bool(user.isTeamSupervisor),
        },
        expires_delta=access_token_expires,
    )

    return {
        "access_token": access_token,
        "token_type": "bearer",
        "userId": user.userId,
        "role": user.role,
        "team": user.team,
        "isTeamSupervisor": bool(user.isTeamSupervisor),
    }

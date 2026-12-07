import hashlib
import uuid
from typing import Optional
from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from app.core.constants import ROLES
from app.core.security import hash_password, verify_password
from app.models.user import User
from app.schemas.user import SecurityCreate, UserCreate, UserRoleUpdate


class UserService:
    """
    Handles User Management: Registration, Authentication, Roles, and Approvals.
    """

    @staticmethod
    def hash_university_id(university_id: str) -> str:
        return hashlib.sha256(university_id.strip().encode()).hexdigest()

    @staticmethod
    def get_by_email(db: Session, email: str) -> Optional[User]:
        return db.query(User).filter(User.email == email).first()

    @staticmethod
    def get_by_university_id(db: Session, hashed_uid: str) -> Optional[User]:
        return db.query(User).filter(User.hashedUniversityId == hashed_uid).first()

    @staticmethod
    def get_by_id(db: Session, user_id: str) -> Optional[User]:
        return db.query(User).filter(User.userId == user_id).first()

    @staticmethod
    def create_user(
        db: Session,
        user_in: UserCreate,
        university_card_url: Optional[str] = None,
    ) -> User:
        """Register a new student account (always pending approval)."""
        hashed_uid = UserService.hash_university_id(user_in.universityId)

        if UserService.get_by_university_id(db, hashed_uid):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="الرقم الجامعي مسجل بالفعل",
            )

        if user_in.email:
            if UserService.get_by_email(db, user_in.email):
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="البريد الإلكتروني مسجل بالفعل",
                )

        db_user = User(
            userId=f"user-{uuid.uuid4()}",
            email=user_in.email,
            hashedUniversityId=hashed_uid,
            phoneNumber=user_in.phoneNumber,
            department=user_in.department,
            passwordHash=hash_password(user_in.password),
            role="student",
            isAnonymous=False,
            isActive=True,
            accountStatus="pending",
            universityCardUrl=university_card_url,
        )

        db.add(db_user)
        db.commit()
        db.refresh(db_user)
        return db_user

    @staticmethod
    def create_security_user(db: Session, payload: SecurityCreate) -> User:
        """Admin-only: create an active security team member or supervisor."""
        hashed_uid = UserService.hash_university_id(payload.universityId)

        if UserService.get_by_university_id(db, hashed_uid):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="الرقم الجامعي مسجل بالفعل",
            )

        if payload.email and UserService.get_by_email(db, payload.email):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="البريد الإلكتروني مسجل بالفعل",
            )

        db_user = User(
            userId=f"user-{uuid.uuid4()}",
            email=payload.email,
            hashedUniversityId=hashed_uid,
            phoneNumber=payload.phoneNumber,
            department=payload.department,
            team=payload.team.value,
            isTeamSupervisor=payload.isTeamSupervisor,
            passwordHash=hash_password(payload.password),
            role="security",
            isAnonymous=False,
            isActive=True,
            accountStatus="active",
        )

        db.add(db_user)
        db.commit()
        db.refresh(db_user)
        return db_user

    @staticmethod
    def authenticate(db: Session, login_id: str, password: str) -> User:
        """Verify university ID or email and password."""
        clean_id = login_id.strip()
        hashed_uid = UserService.hash_university_id(clean_id)
        user = UserService.get_by_university_id(db, hashed_uid)
        if not user:
            user = UserService.get_by_email(db, clean_id)

        if not user:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="ACCOUNT_NOT_FOUND",
            )
        if not user.passwordHash or not verify_password(password, user.passwordHash):
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="INVALID_PASSWORD",
            )

        return user

    @staticmethod
    def update_role(db: Session, user_id: str, role_data: UserRoleUpdate) -> User:
        """Promote or demote a user (Admin only)."""
        user = UserService.get_by_id(db, user_id)
        if not user:
            raise HTTPException(status_code=404, detail="User not found")

        if role_data.role.value not in ROLES:
            raise HTTPException(status_code=400, detail="Invalid role")

        user.role = role_data.role.value
        db.commit()
        db.refresh(user)
        return user

    @staticmethod
    def get_all_users_list(db: Session):
        return db.query(User).order_by(User.createdAt.desc()).all()

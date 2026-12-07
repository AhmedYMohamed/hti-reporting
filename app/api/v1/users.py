from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.v1.auth import get_current_user
from app.core.database import get_db_ops
from app.models.user import User
from app.schemas.user import RejectUserRequest, UserResponse, UserRole, UserRoleUpdate, UserUpdate
from app.services.notification_service import NotificationService
from app.services.user_service import UserService

router = APIRouter()


@router.get("/me", response_model=UserResponse)
def get_my_profile(current_user: User = Depends(get_current_user)):
    return current_user


@router.put("/me", response_model=UserResponse)
def update_my_profile(
    payload: UserUpdate,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    if payload.email is not None:
        current_user.email = payload.email
    if payload.phoneNumber is not None:
        current_user.phoneNumber = payload.phoneNumber
    db.commit()
    db.refresh(current_user)
    return current_user


@router.get("/pending")
def get_pending_users(
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    if current_user.role not in ("admin", "security"):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not authorized")
    users = (
        db.query(User)
        .filter(User.accountStatus == "pending")
        .order_by(User.createdAt.desc())
        .all()
    )
    return [
        {
            "userId": u.userId,
            "email": u.email,
            "phoneNumber": u.phoneNumber,
            "department": u.department,
            "universityCardUrl": u.universityCardUrl,
            "accountStatus": u.accountStatus,
            "createdAt": u.createdAt,
        }
        for u in users
    ]


@router.post("/{user_id}/approve", response_model=UserResponse)
def approve_user(
    user_id: str,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    if current_user.role not in ("admin", "security"):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not authorized")
    user = UserService.get_by_id(db, user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    user.accountStatus = "active"
    user.isActive = True
    user.approvedById = current_user.userId
    user.approvedAt = datetime.now(timezone.utc)
    user.rejectionReason = None
    db.commit()
    db.refresh(user)

    NotificationService.send_notification_to_user(
        user,
        title="تم تفعيل حسابك",
        body="تمت الموافقة على حسابك في نظام بلاغات HTI، يمكنك تسجيل الدخول الآن.",
        data={"type": "account_approved"},
        db=db,
    )
    return user


@router.post("/{user_id}/reject", response_model=UserResponse)
def reject_user(
    user_id: str,
    payload: RejectUserRequest,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    if current_user.role not in ("admin", "security"):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not authorized")
    user = UserService.get_by_id(db, user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    user.accountStatus = "rejected"
    user.isActive = False
    user.rejectionReason = payload.reason
    db.commit()
    db.refresh(user)

    NotificationService.send_notification_to_user(
        user,
        title="تم رفض طلب الحساب",
        body=f"تم رفض طلب تفعيل حسابك: {payload.reason}",
        data={"type": "account_rejected"},
        db=db,
    )
    return user


@router.put("/{user_id}/role", response_model=UserResponse)
def assign_role(
    user_id: str,
    role_data: UserRoleUpdate,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    if current_user.role != "admin" and current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized. Admin privileges required.",
        )

    if user_id == current_user.userId and role_data.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You cannot demote yourself.",
        )

    return UserService.update_role(db, user_id, role_data)


@router.get("/list", summary="Get All Users List")
def get_all_users_list(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db_ops),
):
    if current_user.role != "admin":
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Admin privileges required")

    rows = UserService.get_all_users_list(db)
    data = [
        {
            "user_id": row.userId,
            "email": row.email,
            "phone_number": row.phoneNumber,
            "role": row.role,
            "team": row.team,
            "department": row.department,
            "is_team_supervisor": bool(row.isTeamSupervisor),
            "account_status": row.accountStatus,
            "is_active": bool(row.isActive),
            "created_at": row.createdAt,
        }
        for row in rows
    ]
    return data

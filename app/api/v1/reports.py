import uuid
from typing import List, Optional

from fastapi import APIRouter, Depends, File, Form, HTTPException, Query, UploadFile, status
from sqlalchemy.orm import Session

from app.api.v1.auth import get_current_user
from app.core.database import get_db_ops
from app.models.report import Report
from app.models.report_message import ReportMessage
from app.models.report_status_history import ReportStatusHistory
from app.models.user import User
from app.schemas.message import ReportMessageCreate, ReportMessageResponse
from app.schemas.report import (
    ReportCategory,
    ReportCreate,
    ReportPriority,
    ReportResponse,
    ReportStatusHistoryResponse,
    ReportStatusUpdate,
    ReportUpdate,
)
from app.services.notification_service import NotificationService
from app.services.report_service import ReportService

router = APIRouter()


@router.post("/", response_model=ReportResponse, status_code=status.HTTP_201_CREATED)
async def create_report(
    title: str = Form(...),
    descriptionText: str = Form(...),
    buildingId: str = Form(...),
    locationDetail: Optional[str] = Form(None),
    categoryId: Optional[ReportCategory] = Form(None),
    priority: ReportPriority = Form(ReportPriority.NORMAL),
    location: Optional[str] = Form(""),
    transcribedVoiceText: Optional[str] = Form(None),
    isAnonymous: bool = Form(False),
    files: List[UploadFile] = File(default=[]),
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    report_in = ReportCreate(
        title=title,
        descriptionText=descriptionText,
        buildingId=buildingId,
        locationDetail=locationDetail,
        categoryId=categoryId,
        priority=priority,
        location=location or "",
        transcribedVoiceText=transcribedVoiceText,
        isAnonymous=isAnonymous,
    )
    report = await ReportService.create_report_with_files(db, report_in, current_user, files)
    return ReportService.to_response_dict(report, current_user)


@router.get("/me", response_model=List[ReportResponse])
def get_my_reports(
    skip: int = 0,
    limit: int = 50,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    reports = (
        db.query(Report)
        .filter(Report.userId == current_user.userId)
        .order_by(Report.createdAt.desc())
        .offset(skip)
        .limit(limit)
        .all()
    )
    return [ReportService.to_response_dict(r, current_user) for r in reports]


@router.get("/", response_model=List[ReportResponse])
def list_reports(
    skip: int = 0,
    limit: int = 20,
    status_filter: Optional[str] = Query(None, alias="status"),
    category_id: Optional[str] = Query(None, alias="categoryId"),
    building_id: Optional[str] = Query(None, alias="buildingId"),
    team: Optional[str] = None,
    priority: Optional[str] = None,
    assigned_to: Optional[str] = Query(None, alias="assignedToId"),
    unassigned: Optional[bool] = None,
    overdue: Optional[bool] = None,
    anonymous: Optional[bool] = None,
    q: Optional[str] = None,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    if current_user.role not in ("admin", "security"):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="غير مصرح")
    reports = ReportService.list_reports(
        db,
        current_user,
        skip=skip,
        limit=limit,
        status_filter=status_filter,
        category_id=category_id,
        building_id=building_id,
        team=team,
        priority=priority,
        assigned_to=assigned_to,
        unassigned=unassigned,
        overdue=overdue,
        anonymous=anonymous,
        q=q,
    )
    return [ReportService.to_response_dict(r, current_user) for r in reports]


@router.get("/{report_id}", response_model=ReportResponse)
def get_report(
    report_id: str,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    report = ReportService.get_report(db, report_id, current_user)
    return ReportService.to_response_dict(report, current_user)


@router.delete("/{report_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_report(
    report_id: str,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    ReportService.delete_report(db, report_id, current_user)


@router.put("/{report_id}/status", response_model=ReportResponse)
def update_report_status(
    report_id: str,
    status_in: ReportStatusUpdate,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    report = ReportService.update_report_status(db, report_id, status_in, current_user)
    return ReportService.to_response_dict(report, current_user)


@router.put("/{report_id}", response_model=ReportResponse)
def update_report_by_user(
    report_id: str,
    update_in: ReportUpdate,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    report = ReportService.update_report_by_user(db, report_id, update_in, current_user)
    return ReportService.to_response_dict(report, current_user)


@router.get("/{report_id}/history", response_model=List[ReportStatusHistoryResponse])
def get_report_history(
    report_id: str,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    ReportService.get_report(db, report_id, current_user)
    return (
        db.query(ReportStatusHistory)
        .filter(ReportStatusHistory.reportId == report_id)
        .order_by(ReportStatusHistory.createdAt.asc())
        .all()
    )


@router.get("/{report_id}/messages", response_model=List[ReportMessageResponse])
def get_report_messages(
    report_id: str,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    report = ReportService.get_report(db, report_id, current_user)
    msgs = (
        db.query(ReportMessage)
        .filter(ReportMessage.reportId == report_id)
        .order_by(ReportMessage.createdAt.asc())
        .all()
    )
    if report.isAnonymous and current_user.role in ("security", "admin"):
        return [
            ReportMessageResponse.model_validate(m).model_copy(update={"senderId": "مجهول"})
            for m in msgs
        ]
    return msgs


@router.post("/{report_id}/messages", response_model=ReportMessageResponse, status_code=status.HTTP_201_CREATED)
def send_report_message(
    report_id: str,
    payload: ReportMessageCreate,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(get_current_user),
):
    report = ReportService.get_report(db, report_id, current_user)
    sender_role = "student" if current_user.role == "student" else "security"

    msg = ReportMessage(
        messageId=f"msg-{uuid.uuid4()}",
        reportId=report_id,
        senderId=current_user.userId,
        senderRole=sender_role,
        messageText=payload.messageText,
    )
    db.add(msg)
    db.commit()
    db.refresh(msg)

    if sender_role == "security" and report.userId:
        reporter = db.query(User).filter(User.userId == report.userId).first()
        if reporter:
            NotificationService.send_notification_to_user(
                reporter,
                title="رسالة جديدة من الأمن",
                body=f"رد جديد على بلاغك '{report.title}'",
                data={"type": "message", "reportId": report_id},
                db=db,
            )

    if report.isAnonymous and current_user.role in ("security", "admin") and sender_role == "student":
        return ReportMessageResponse.model_validate(msg).model_copy(update={"senderId": "مجهول"})
    return msg

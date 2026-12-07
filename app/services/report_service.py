import uuid
from datetime import datetime, timedelta, timezone
from typing import List, Optional

from starlette.concurrency import run_in_threadpool
from fastapi import HTTPException, UploadFile, status
from sqlalchemy import or_
from sqlalchemy.orm import Session, joinedload

from app.core.constants import CATEGORY_TEAM, SECURITY_TEAMS, STATUS_LABELS_AR, TEAM_LABELS_AR
from app.models.attachment import Attachment
from app.models.building import Building
from app.models.report import Report
from app.models.report_status_history import ReportStatusHistory
from app.models.user import User
from app.schemas.report import ReportCreate, ReportStatusUpdate, ReportUpdate
from app.services.blob_service import BlobStorageService
from app.services.notification_service import NotificationService

ALLOWED_TRANSITIONS = {
    "Submitted": {"UnderReview", "Assigned", "Rejected"},
    "UnderReview": {"Assigned", "Rejected", "ReturnedToReporter"},
    "Assigned": {"InProgress", "Rejected"},
    "InProgress": {"Resolved", "Rejected"},
    "ReturnedToReporter": {"Submitted"},
    "Resolved": set(),
    "Rejected": set(),
}


class ReportService:
    @staticmethod
    def _record_history(
        db: Session,
        report_id: str,
        from_status: Optional[str],
        to_status: str,
        changed_by_id: Optional[str],
        note: Optional[str] = None,
    ) -> None:
        entry = ReportStatusHistory(
            statusHistoryId=f"hist-{uuid.uuid4()}",
            reportId=report_id,
            fromStatus=from_status,
            toStatus=to_status,
            changedById=changed_by_id,
            note=note,
        )
        db.add(entry)

    @staticmethod
    def _check_view_access(report: Report, current_user: User) -> None:
        if current_user.role == "admin":
            return
        if current_user.role == "student":
            if report.userId != current_user.userId:
                raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="غير مصرح لك بعرض هذا البلاغ")
            return
        if current_user.role == "security":
            if report.team != current_user.team:
                raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="البلاغ تابع لفريق آخر")
            return
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="غير مصرح")

    @staticmethod
    def to_response_dict(report: Report, viewer: User) -> dict:
        hide_identity = bool(report.isAnonymous) and viewer.role in ("security", "admin")
        return {
            "reportId": report.reportId,
            "title": report.title,
            "descriptionText": report.descriptionText,
            "categoryId": report.categoryId,
            "status": report.status,
            "buildingId": report.buildingId,
            "buildingName": report.building.nameAr if report.building else report.buildingId,
            "locationDetail": report.locationDetail,
            "priority": report.priority or "normal",
            "team": report.team or "security",
            "assignedToId": report.assignedToId,
            "isAnonymous": bool(report.isAnonymous),
            "location": report.locationRaw or "",
            "latitude": report.latitude,
            "longitude": report.longitude,
            "aiConfidence": report.aiConfidence,
            "createdAt": report.createdAt,
            "updatedAt": report.updatedAt,
            "userId": None if hide_identity else report.userId,
            "reporterName": None if hide_identity else (report.user.email or report.user.userId if report.user else None),
            "transcribedVoiceText": report.transcribedVoiceText,
            "securityNote": report.securityNote,
            "attachments": report.attachments or [],
        }

    @staticmethod
    async def create_report_with_files(
        db: Session,
        report_in: ReportCreate,
        current_user: User,
        files: Optional[List[UploadFile]] = None,
    ) -> Report:
        building = db.query(Building).filter(Building.code == report_in.buildingId, Building.isActive == True).first()
        if not building:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="المبنى المحدد غير موجود")

        cat_val = report_in.categoryId.value if report_in.categoryId else "admin_complaints"
        team_val = CATEGORY_TEAM.get(cat_val, "security")
        report_id = f"rep-{uuid.uuid4()}"

        db_report = Report(
            reportId=report_id,
            userId=current_user.userId,
            buildingId=report_in.buildingId,
            locationDetail=report_in.locationDetail,
            title=report_in.title,
            descriptionText=report_in.descriptionText,
            locationRaw=report_in.location or "",
            status="Submitted",
            categoryId=cat_val,
            priority=report_in.priority.value if report_in.priority else "normal",
            team=team_val,
            isAnonymous=bool(report_in.isAnonymous),
            transcribedVoiceText=report_in.transcribedVoiceText,
        )
        db.add(db_report)
        db.flush()

        if files:
            blob = BlobStorageService()
            for f in files[:5]:
                if not f or not f.filename:
                    continue
                content = await f.read()
                if not content:
                    continue
                file_url = await run_in_threadpool(
                    blob.upload_file,
                    content,
                    f.filename,
                    f.content_type or "application/octet-stream",
                    "reports",
                )
                if not file_url:
                    continue
                ctype = (f.content_type or "").lower()
                if ctype.startswith("video/"):
                    ftype = "video"
                elif ctype.startswith("audio/"):
                    ftype = "audio"
                elif ctype.startswith("image/"):
                    ftype = "image"
                else:
                    ftype = "document"
                db.add(
                    Attachment(
                        attachmentId=f"att-{uuid.uuid4()}",
                        reportId=report_id,
                        blobStorageUri=file_url,
                        mimeType=(f.content_type or "application/octet-stream")[:100],
                        fileType=ftype,
                        fileSizeBytes=len(content),
                    )
                )

        ReportService._record_history(
            db,
            report_id=report_id,
            from_status=None,
            to_status="Submitted",
            changed_by_id=current_user.userId,
            note="تم إرسال البلاغ",
        )

        db.commit()
        db.refresh(db_report)
        return db_report

    @staticmethod
    def list_reports(
        db: Session,
        current_user: User,
        skip: int = 0,
        limit: int = 20,
        status_filter: Optional[str] = None,
        category_id: Optional[str] = None,
        building_id: Optional[str] = None,
        team: Optional[str] = None,
        priority: Optional[str] = None,
        assigned_to: Optional[str] = None,
        unassigned: Optional[bool] = None,
        overdue: Optional[bool] = None,
        anonymous: Optional[bool] = None,
        q: Optional[str] = None,
    ) -> List[Report]:
        query = db.query(Report).options(
            joinedload(Report.attachments),
            joinedload(Report.building),
            joinedload(Report.user),
        )

        if current_user.role == "student":
            query = query.filter(Report.userId == current_user.userId)
        elif current_user.role == "security":
            query = query.filter(Report.team == current_user.team)
            if not current_user.isTeamSupervisor:
                query = query.filter(
                    or_(Report.assignedToId == None, Report.assignedToId == current_user.userId)
                )
        elif current_user.role == "admin":
            if team:
                query = query.filter(Report.team == team)

        if status_filter:
            query = query.filter(Report.status == status_filter)
        if category_id:
            query = query.filter(Report.categoryId == category_id)
        if building_id:
            query = query.filter(Report.buildingId == building_id)
        if priority:
            query = query.filter(Report.priority == priority)
        if assigned_to:
            query = query.filter(Report.assignedToId == assigned_to)
        if unassigned is True:
            query = query.filter(Report.assignedToId == None)
        if anonymous is not None:
            query = query.filter(Report.isAnonymous == anonymous)
        if overdue is True:
            cutoff = datetime.now(timezone.utc).replace(tzinfo=None) - timedelta(hours=48)
            query = query.filter(
                Report.status.notin_(["Resolved", "Rejected"]),
                Report.createdAt <= cutoff,
            )
        if q:
            like_q = f"%{q.strip()}%"
            query = query.filter(or_(Report.title.ilike(like_q), Report.descriptionText.ilike(like_q)))

        return query.order_by(Report.createdAt.desc()).offset(skip).limit(limit).all()

    @staticmethod
    def get_report(db: Session, report_id: str, current_user: User) -> Report:
        report = (
            db.query(Report)
            .options(
                joinedload(Report.attachments),
                joinedload(Report.building),
                joinedload(Report.user),
            )
            .filter(Report.reportId == report_id)
            .first()
        )
        if not report:
            raise HTTPException(status_code=404, detail="البلاغ غير موجود")
        ReportService._check_view_access(report, current_user)
        return report

    @staticmethod
    def delete_report(db: Session, report_id: str, current_user: User) -> None:
        report = db.query(Report).filter(Report.reportId == report_id).first()
        if not report:
            raise HTTPException(status_code=404, detail="البلاغ غير موجود")
        if current_user.role != "admin":
            if report.userId != current_user.userId or report.status != "Submitted":
                raise HTTPException(status_code=403, detail="لا يمكن حذف البلاغ بعد بدء التعامل معه")
        db.delete(report)
        db.commit()

    @staticmethod
    def update_report_status(
        db: Session,
        report_id: str,
        status_in: ReportStatusUpdate,
        current_user: User,
    ) -> Report:
        if current_user.role not in ("security", "admin"):
            raise HTTPException(status_code=403, detail="غير مصرح بتغيير حالة البلاغ")

        report = db.query(Report).filter(Report.reportId == report_id).first()
        if not report:
            raise HTTPException(status_code=404, detail="البلاغ غير موجود")

        if current_user.role == "security" and report.team != current_user.team:
            raise HTTPException(status_code=403, detail="البلاغ تابع لفريق آخر")

        old_status = report.status
        new_status = status_in.status.value
        if new_status != old_status:
            allowed = ALLOWED_TRANSITIONS.get(old_status, set())
            if new_status not in allowed:
                raise HTTPException(
                    status_code=400,
                    detail=f"لا يمكن تحويل الحالة من {STATUS_LABELS_AR.get(old_status, old_status)} إلى {STATUS_LABELS_AR.get(new_status, new_status)}",
                )
            report.status = new_status

        if status_in.priority is not None:
            report.priority = status_in.priority.value
        if status_in.assignedToId is not None:
            report.assignedToId = status_in.assignedToId

        note = status_in.resolved_note()
        if note is not None:
            report.securityNote = note

        ReportService._record_history(
            db,
            report_id=report.reportId,
            from_status=old_status,
            to_status=new_status,
            changed_by_id=current_user.userId,
            note=note,
        )
        db.commit()
        db.refresh(report)

        if report.userId:
            reporter = db.query(User).filter(User.userId == report.userId).first()
            if reporter:
                status_ar = STATUS_LABELS_AR.get(new_status, new_status)
                NotificationService.send_notification_to_user(
                    reporter,
                    title="تحديث حالة البلاغ",
                    body=f"تم تحديث حالة بلاغك '{report.title}' إلى: {status_ar}",
                    data={"type": "status_update", "reportId": report.reportId},
                    db=db,
                )

        return report

    @staticmethod
    def update_report_by_user(
        db: Session,
        report_id: str,
        update_in: ReportUpdate,
        current_user: User,
    ) -> Report:
        report = db.query(Report).filter(Report.reportId == report_id).first()
        if not report:
            raise HTTPException(status_code=404, detail="البلاغ غير موجود")
        if report.userId != current_user.userId:
            raise HTTPException(status_code=403, detail="غير مصرح")
        if report.status not in ("ReturnedToReporter", "Submitted"):
            raise HTTPException(status_code=400, detail="لا يمكن تعديل البلاغ في هذه الحالة")

        if update_in.title is not None:
            report.title = update_in.title
        if update_in.descriptionText is not None:
            report.descriptionText = update_in.descriptionText
        if update_in.locationDetail is not None:
            report.locationDetail = update_in.locationDetail
        if update_in.buildingId is not None:
            report.buildingId = update_in.buildingId

        if report.status == "ReturnedToReporter":
            old_status = report.status
            report.status = "Submitted"
            ReportService._record_history(
                db,
                report_id=report.reportId,
                from_status=old_status,
                to_status="Submitted",
                changed_by_id=current_user.userId,
                note="تم تعديل البلاغ وإعادة إرساله",
            )

        db.commit()
        db.refresh(report)
        return report

    @staticmethod
    def assign_report(
        db: Session,
        report_id: str,
        assigned_to_id: str,
        priority: Optional[str],
        current_user: User,
    ) -> Report:
        if current_user.role not in ("security", "admin"):
            raise HTTPException(status_code=403, detail="غير مصرح")

        report = db.query(Report).filter(Report.reportId == report_id).first()
        if not report:
            raise HTTPException(status_code=404, detail="البلاغ غير موجود")

        target_user = db.query(User).filter(User.userId == assigned_to_id).first()
        if not target_user or target_user.role not in ("security", "admin"):
            raise HTTPException(status_code=404, detail="عضو الفريق غير موجود")

        if current_user.role == "security":
            if report.team != current_user.team:
                raise HTTPException(status_code=403, detail="البلاغ تابع لفريق آخر")
            if not current_user.isTeamSupervisor:
                if assigned_to_id != current_user.userId or report.assignedToId is not None:
                    raise HTTPException(status_code=403, detail="يمكنك فقط تعيين البلاغات غير المسندة لنفسك")
            if target_user.team != report.team:
                raise HTTPException(status_code=400, detail="الفرد مش في نفس الفريق")
        else:
            if target_user.role == "security" and target_user.team != report.team:
                raise HTTPException(status_code=400, detail="الفرد مش في نفس الفريق")

        old_status = report.status
        report.assignedToId = assigned_to_id
        if priority:
            report.priority = priority
        if report.status in ("Submitted", "UnderReview"):
            report.status = "Assigned"

        ReportService._record_history(
            db,
            report_id=report.reportId,
            from_status=old_status,
            to_status=report.status,
            changed_by_id=current_user.userId,
            note=f"تم إسناد البلاغ إلى {target_user.email or target_user.userId}",
        )
        db.commit()
        db.refresh(report)
        return report

    @staticmethod
    def change_report_team(
        db: Session,
        report_id: str,
        new_team: str,
        current_user: User,
    ) -> Report:
        if new_team not in SECURITY_TEAMS:
            raise HTTPException(status_code=400, detail="فريق غير صالح")

        report = db.query(Report).filter(Report.reportId == report_id).first()
        if not report:
            raise HTTPException(status_code=404, detail="البلاغ غير موجود")

        if current_user.role == "security":
            if not current_user.isTeamSupervisor or report.team != current_user.team:
                raise HTTPException(status_code=403, detail="فقط مشرف الفريق أو الإدارة يمكنه إعادة التوجيه")
        elif current_user.role != "admin":
            raise HTTPException(status_code=403, detail="غير مصرح")

        old_team = report.team
        report.team = new_team
        report.assignedToId = None

        ReportService._record_history(
            db,
            report_id=report.reportId,
            from_status=report.status,
            to_status=report.status,
            changed_by_id=current_user.userId,
            note=f"تم إعادة توجيه البلاغ من {TEAM_LABELS_AR.get(old_team, old_team)} إلى {TEAM_LABELS_AR.get(new_team, new_team)}",
        )
        db.commit()
        db.refresh(report)
        return report

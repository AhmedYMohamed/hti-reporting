import logging
import uuid
from typing import Optional, Dict, Any
from app.models.notification import Notification
from app.models.user import User

logger = logging.getLogger(__name__)


class NotificationService:
    """
    In-App Notification Service (stores notifications in Ops DB).
    """

    @classmethod
    def send_notification_to_user(
        cls,
        user: Any,
        title: str,
        body: str,
        data: Optional[Dict[str, Any]] = None,
        db: Optional[Any] = None,
    ) -> bool:
        if not user or not db:
            return False

        try:
            notif = Notification(
                notificationId=f"notif-{uuid.uuid4()}",
                userId=user.userId,
                title=title,
                body=body,
                type=data.get("type") if data else None,
                reportId=data.get("reportId") if data else None,
                isRead=False,
            )
            db.add(notif)
            db.commit()
            return True
        except Exception as e:
            logger.error(f"Error persisting notification to DB: {e}")
            return False

    @classmethod
    def notify_admins(
        cls,
        db: Any,
        title: str,
        body: str,
        report_id: Optional[str] = None,
        notif_type: str = "system",
    ) -> int:
        if not db:
            return 0
        admins = db.query(User).filter(User.role == "admin", User.isActive == True).all()
        count = 0
        for admin in admins:
            ok = cls.send_notification_to_user(
                admin,
                title,
                body,
                data={"type": notif_type, "reportId": report_id},
                db=db,
            )
            if ok:
                count += 1
        return count

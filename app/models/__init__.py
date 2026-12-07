from app.core.database import BaseOps

# Import all models
from app.models.user import User
from app.models.building import Building
from app.models.report import Report
from app.models.attachment import Attachment
from app.models.report_message import ReportMessage
from app.models.report_status_history import ReportStatusHistory

# Export for convenience
__all__ = [
    "BaseOps",
    "User",
    "Building",
    "Report",
    "Attachment",
    "ReportMessage",
    "ReportStatusHistory",
]

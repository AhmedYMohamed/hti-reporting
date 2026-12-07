from sqlalchemy import Column, String, DateTime, ForeignKey, UnicodeText, func
from sqlalchemy.orm import relationship

from app.core.database import BaseOps


class ReportStatusHistory(BaseOps):
    __tablename__ = "ReportStatusHistory"
    __table_args__ = {"schema": "dbo"}

    statusHistoryId = Column("statusHistoryId", String(450), primary_key=True, index=True)
    reportId = Column(
        "reportId",
        String(450),
        ForeignKey("dbo.Report.reportId", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    fromStatus = Column("fromStatus", String(50), nullable=True)
    toStatus = Column("toStatus", String(50), nullable=False)
    changedById = Column(
        "changedById",
        String(450),
        ForeignKey("dbo.User.userId", ondelete="NO ACTION"),
        nullable=True,
    )
    note = Column("note", UnicodeText, nullable=True)
    createdAt = Column("createdAt", DateTime, nullable=False, server_default=func.getutcdate())

    report = relationship("Report", back_populates="statusHistory")
    changedBy = relationship("User", foreign_keys=[changedById])

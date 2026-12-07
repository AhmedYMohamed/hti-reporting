from sqlalchemy import Column, String, Float, DateTime, ForeignKey, func, CheckConstraint, Unicode, UnicodeText, Boolean, text
from sqlalchemy.orm import relationship

from app.core.database import BaseOps


class Report(BaseOps):
    __tablename__ = "Report"
    __table_args__ = {"schema": "dbo"}

    # Primary Key
    reportId = Column("reportId", String(450), primary_key=True, index=True)

    # Foreign Keys
    userId = Column(
        "userId",
        String(450),
        ForeignKey("dbo.User.userId", ondelete="NO ACTION"),
        nullable=True,
    )
    buildingId = Column(
        "buildingId",
        String(20),
        ForeignKey("dbo.Building.code", ondelete="NO ACTION"),
        nullable=False,
        index=True,
    )
    assignedToId = Column(
        "assignedToId",
        String(450),
        ForeignKey("dbo.User.userId", ondelete="NO ACTION"),
        nullable=True,
    )

    # Core Data Columns
    title = Column("title", Unicode(500), nullable=False)
    descriptionText = Column("descriptionText", UnicodeText, nullable=False)
    locationRaw = Column("locationRaw", Unicode(2048), nullable=True)
    locationDetail = Column("locationDetail", Unicode(500), nullable=True)
    latitude = Column("latitude", Float, nullable=True)
    longitude = Column("longitude", Float, nullable=True)

    status = Column("status", String(50), nullable=False, default="Submitted")
    categoryId = Column("categoryId", String(100), nullable=False)
    priority = Column("priority", String(20), nullable=False, default="normal", server_default=text("'normal'"))
    team = Column("team", String(50), nullable=False, index=True, default="security", server_default=text("'security'"))
    isAnonymous = Column("isAnonymous", Boolean, nullable=False, default=False, server_default=text("0"))

    # Metadata & AI
    aiConfidence = Column(
        "aiConfidence",
        Float,
        CheckConstraint("aiConfidence >= 0 AND aiConfidence <= 1"),
        nullable=True,
    )
    transcribedVoiceText = Column("transcribedVoiceText", UnicodeText, nullable=True)
    securityNote = Column("securityNote", UnicodeText, nullable=True)

    # Timestamps
    createdAt = Column(
        "createdAt",
        DateTime,
        nullable=False,
        server_default=func.getutcdate(),
    )
    updatedAt = Column(
        "updatedAt",
        DateTime,
        nullable=False,
        server_default=func.getutcdate(),
        onupdate=func.getutcdate(),
    )

    # Relationships
    user = relationship("User", foreign_keys=[userId], back_populates="reports")
    assignedTo = relationship("User", foreign_keys=[assignedToId])
    building = relationship("Building", foreign_keys=[buildingId])
    attachments = relationship(
        "Attachment",
        back_populates="report",
        cascade="all, delete-orphan",
    )
    messages = relationship(
        "ReportMessage",
        back_populates="report",
        cascade="all, delete-orphan",
    )
    statusHistory = relationship(
        "ReportStatusHistory",
        back_populates="report",
        cascade="all, delete-orphan",
        order_by="ReportStatusHistory.createdAt",
    )

    def __repr__(self):
        return f"<Report(reportId={self.reportId}, title={self.title})>"

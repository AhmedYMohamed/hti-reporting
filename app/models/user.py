from sqlalchemy import Column, String, Boolean, DateTime, func, CheckConstraint, Unicode, Index, text
from sqlalchemy.orm import relationship

from app.core.database import BaseOps


class User(BaseOps):
    __tablename__ = "User"
    __table_args__ = (
        CheckConstraint(
            "(isAnonymous = 1) OR (email IS NOT NULL) OR (phoneNumber IS NOT NULL) OR (hashedUniversityId IS NOT NULL)",
            name="CK_User_ContactInfo",
        ),
        Index("IX_User_HashedNationalId", "hashedNationalId", unique=True, mssql_where=text("hashedNationalId IS NOT NULL")),
        Index("IX_User_HashedUniversityId", "hashedUniversityId", unique=True, mssql_where=text("hashedUniversityId IS NOT NULL")),
        {"schema": "dbo"},
    )

    # Primary Key
    userId = Column("userId", String(450), primary_key=True, index=True)

    # Attributes
    isAnonymous = Column("isAnonymous", Boolean, nullable=False, default=False)
    createdAt = Column("createdAt", DateTime, nullable=False, server_default=func.getutcdate())
    role = Column("role", String(50), nullable=False, default="student")

    email = Column("email", String(256), nullable=True)
    phoneNumber = Column("phoneNumber", String(20), nullable=True)
    hashedNationalId = Column("hashedNationalId", String(256), nullable=True)
    hashedUniversityId = Column("hashedUniversityId", String(256), nullable=True)
    hashedDeviceId = Column("hashedDeviceId", String(256), nullable=True)
    passwordHash = Column(String(256), nullable=True)

    # HTI Campus Fields
    department = Column("department", Unicode(120), nullable=True)
    team = Column("team", String(50), nullable=True)
    isActive = Column("isActive", Boolean, nullable=False, default=True, server_default=text("1"))
    isTeamSupervisor = Column("isTeamSupervisor", Boolean, nullable=False, default=False, server_default=text("0"))

    # Account Approval Fields
    accountStatus = Column("accountStatus", String(20), nullable=False, default="pending", server_default=text("'pending'"))
    universityCardUrl = Column("universityCardUrl", String(2048), nullable=True)
    approvedById = Column("approvedById", String(450), nullable=True)
    approvedAt = Column("approvedAt", DateTime, nullable=True)
    rejectionReason = Column("rejectionReason", Unicode(500), nullable=True)

    # Relationships
    reports = relationship("Report", foreign_keys="[Report.userId]", back_populates="user")

    def __repr__(self):
        return f"<User(userId={self.userId}, role={self.role}, team={self.team})>"

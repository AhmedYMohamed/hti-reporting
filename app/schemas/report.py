from pydantic import BaseModel, Field, ConfigDict, computed_field
from typing import Optional, List
from datetime import datetime, timezone
from enum import Enum

from app.schemas.attachment import AttachmentResponse, AttachmentCreate


class ReportStatus(str, Enum):
    SUBMITTED = "Submitted"
    UNDER_REVIEW = "UnderReview"
    ASSIGNED = "Assigned"
    IN_PROGRESS = "InProgress"
    RESOLVED = "Resolved"
    REJECTED = "Rejected"
    RETURNED_TO_REPORTER = "ReturnedToReporter"


class ReportCategory(str, Enum):
    SECURITY_SAFETY = "security_safety"
    CONDUCT_VIOLATIONS = "conduct_violations"
    BULLYING_HARASSMENT = "bullying_harassment"
    MAINTENANCE_FAULTS = "maintenance_faults"
    CLEANLINESS = "cleanliness"
    UTILITIES = "utilities"
    HALLS_FACILITIES = "halls_facilities"
    NETWORK_IT = "network_it"
    TRANSPORT_WAITING = "transport_waiting"
    MEDICAL_EMERGENCY = "medical_emergency"
    ADMIN_COMPLAINTS = "admin_complaints"


class ReportPriority(str, Enum):
    LOW = "low"
    NORMAL = "normal"
    HIGH = "high"
    URGENT = "urgent"


class ReportBase(BaseModel):
    title: str = Field(..., min_length=3, max_length=500)
    descriptionText: str = Field(..., min_length=5)
    categoryId: Optional[ReportCategory] = None

    model_config = ConfigDict(
        populate_by_name=True,
        from_attributes=True,
    )


class ReportCreate(ReportBase):
    buildingId: str = Field(..., min_length=1, max_length=20, description="HTI Building code")
    locationDetail: Optional[str] = Field(None, max_length=500)
    priority: ReportPriority = ReportPriority.NORMAL
    location: Optional[str] = Field("", description="Optional physical address or GPS label")
    transcribedVoiceText: Optional[str] = None
    isAnonymous: bool = Field(False, description="True if reporter wants to remain anonymous")
    hashedDeviceId: Optional[str] = None
    createdAt: Optional[datetime] = None
    attachments: List[AttachmentCreate] = []


class ReportUpdate(BaseModel):
    title: Optional[str] = Field(None, min_length=3, max_length=500)
    descriptionText: Optional[str] = Field(None, min_length=5)
    status: Optional[ReportStatus] = None
    categoryId: Optional[ReportCategory] = None
    buildingId: Optional[str] = None
    locationDetail: Optional[str] = None
    priority: Optional[ReportPriority] = None
    location: Optional[str] = None


class ReportStatusUpdate(BaseModel):
    status: ReportStatus
    priority: Optional[ReportPriority] = None
    assignedToId: Optional[str] = None
    securityNote: Optional[str] = None
    notes: Optional[str] = None
    officerNote: Optional[str] = None

    def resolved_note(self) -> Optional[str]:
        return self.securityNote or self.notes or self.officerNote


class ReportAssignRequest(BaseModel):
    assignedToId: str
    priority: Optional[ReportPriority] = None


class ReportTeamUpdate(BaseModel):
    team: str


class ReportStatusHistoryResponse(BaseModel):
    statusHistoryId: str
    reportId: str
    fromStatus: Optional[str] = None
    toStatus: str
    changedById: Optional[str] = None
    note: Optional[str] = None
    createdAt: datetime

    model_config = ConfigDict(from_attributes=True)


class ReportResponse(ReportBase):
    reportId: str
    status: ReportStatus
    buildingId: str
    buildingName: Optional[str] = None
    locationDetail: Optional[str] = None
    priority: ReportPriority = ReportPriority.NORMAL
    team: str = "security"
    assignedToId: Optional[str] = None
    isAnonymous: bool = False
    location: Optional[str] = ""
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    aiConfidence: Optional[float] = None
    createdAt: datetime
    updatedAt: datetime
    userId: Optional[str] = None
    reporterName: Optional[str] = None
    transcribedVoiceText: Optional[str] = None
    securityNote: Optional[str] = None
    reportUrl: Optional[str] = None
    attachments: List[AttachmentResponse] = []

    @computed_field
    @property
    def hoursOpen(self) -> int:
        if not self.createdAt:
            return 0
        created = self.createdAt
        if created.tzinfo is None:
            created = created.replace(tzinfo=timezone.utc)
        now = datetime.now(timezone.utc)
        diff = now - created
        return max(0, int(diff.total_seconds() // 3600))

    @computed_field
    @property
    def isOverdue(self) -> bool:
        if self.status in (ReportStatus.RESOLVED, ReportStatus.REJECTED):
            return False
        return self.hoursOpen >= 48

    model_config = ConfigDict(
        from_attributes=True,
        populate_by_name=True,
    )

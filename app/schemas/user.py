from pydantic import BaseModel, EmailStr, Field
from typing import Optional
from datetime import datetime
from enum import Enum


class UserListResponse(BaseModel):
    """Schema for listing users (admin view)"""
    user_id: str
    email: Optional[str] = None
    phone_number: Optional[str] = None
    role: str
    team: Optional[str] = None
    department: Optional[str] = None
    is_team_supervisor: bool = False
    account_status: str = "pending"
    is_active: bool = True
    is_anonymous: bool = False
    created_at: datetime


class UserDemographicResponse(BaseModel):
    """Response for demographic breakdown"""
    role: str
    is_anonymous: bool
    account_age_segment: str
    user_count: int

    class Config:
        from_attributes = True


class UserRole(str, Enum):
    STUDENT = "student"
    SECURITY = "security"
    ADMIN = "admin"


class SecurityTeam(str, Enum):
    SECURITY = "security"
    MAINTENANCE = "maintenance"
    CLEANING = "cleaning"
    MEDICAL = "medical"


# Base shared properties
class UserBase(BaseModel):
    email: Optional[EmailStr] = None
    phoneNumber: Optional[str] = Field(None, pattern=r"^\+?[0-9]{7,15}$")
    hashedDeviceId: Optional[str] = None


# Registration Input (Student self-registration)
class UserCreate(UserBase):
    universityId: str = Field(..., min_length=3, description="Student University ID")
    password: str = Field(..., min_length=6, description="Account password")
    department: Optional[str] = None


# Admin-only Security Account Creation
class SecurityCreate(UserCreate):
    team: SecurityTeam
    isTeamSupervisor: bool = False


# Login Input
class UserLogin(BaseModel):
    universityId: str
    password: str


# Role Update Input (For Admin dashboard)
class UserRoleUpdate(BaseModel):
    role: UserRole


# Reject Account Input
class RejectUserRequest(BaseModel):
    reason: str = Field(..., min_length=2, max_length=500)


# Output Response (Sanitized - No Passwords)
class UserResponse(UserBase):
    userId: str
    role: str = "student"
    isAnonymous: bool = False
    createdAt: datetime
    universityId: Optional[str] = None
    department: Optional[str] = None
    team: Optional[str] = None
    isActive: bool = True
    isTeamSupervisor: bool = False
    accountStatus: str = "pending"
    universityCardUrl: Optional[str] = None
    rejectionReason: Optional[str] = None

    class Config:
        from_attributes = True


# Profile Update Input
class UserUpdate(BaseModel):
    email: Optional[EmailStr] = None
    phoneNumber: Optional[str] = None

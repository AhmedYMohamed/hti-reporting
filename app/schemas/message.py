from pydantic import BaseModel, Field
from datetime import datetime


class ReportMessageCreate(BaseModel):
    messageText: str = Field(..., min_length=1, description="Content of the chat message")


class ReportMessageResponse(BaseModel):
    messageId: str
    reportId: str
    senderId: str
    senderRole: str
    messageText: str
    createdAt: datetime

    class Config:
        from_attributes = True

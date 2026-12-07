from pydantic import BaseModel, ConfigDict


class BuildingResponse(BaseModel):
    code: str
    nameAr: str
    nameEn: str
    facultyAr: str | None = None
    facultyEn: str | None = None
    isAcademic: bool = True
    sortOrder: int = 0
    model_config = ConfigDict(from_attributes=True)

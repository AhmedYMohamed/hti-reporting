from sqlalchemy import Column, String, Boolean, Integer, Unicode
from app.core.database import BaseOps


class Building(BaseOps):
    __tablename__ = "Building"
    __table_args__ = {"schema": "dbo"}

    code = Column("code", String(20), primary_key=True)
    nameAr = Column("nameAr", Unicode(120), nullable=False)
    nameEn = Column("nameEn", String(120), nullable=False)
    facultyAr = Column("facultyAr", Unicode(160), nullable=True)
    facultyEn = Column("facultyEn", String(160), nullable=True)
    isAcademic = Column("isAcademic", Boolean, nullable=False, default=True)
    sortOrder = Column("sortOrder", Integer, nullable=False, default=0)
    isActive = Column("isActive", Boolean, nullable=False, default=True)

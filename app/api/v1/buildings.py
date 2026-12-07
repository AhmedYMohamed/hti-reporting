from typing import List
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.database import get_db_ops
from app.models.building import Building
from app.schemas.building import BuildingResponse

router = APIRouter()


@router.get("/", response_model=List[BuildingResponse])
def list_buildings(db: Session = Depends(get_db_ops)):
    return (
        db.query(Building)
        .filter(Building.isActive == True)
        .order_by(Building.sortOrder.asc())
        .all()
    )

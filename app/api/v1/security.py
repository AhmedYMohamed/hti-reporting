from datetime import datetime, timedelta, timezone
from typing import List, Optional

import requests
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.api.v1.auth import get_current_user
from app.core.constants import REPORT_PRIORITIES, REPORT_STATUSES, SECURITY_TEAMS
from app.core.database import get_db_ops
from app.models.report import Report
from app.models.user import User
from app.schemas.report import ReportAssignRequest, ReportResponse, ReportTeamUpdate
from app.services.report_service import ReportService

router = APIRouter()


def require_security_or_admin(current_user: User = Depends(get_current_user)) -> User:
    if current_user.role not in ("security", "admin"):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="غير مصرح — صلاحية أمن الجامعة أو الإدارة مطلوبة",
        )
    return current_user


@router.get("/reports", response_model=List[ReportResponse])
def get_security_reports(
    skip: int = 0,
    limit: int = 50,
    status_filter: Optional[str] = Query(None, alias="status"),
    priority: Optional[str] = None,
    building_id: Optional[str] = Query(None, alias="buildingId"),
    assigned_to: Optional[str] = Query(None, alias="assignedToId"),
    unassigned: Optional[bool] = None,
    overdue: Optional[bool] = None,
    anonymous: Optional[bool] = None,
    team: Optional[str] = None,
    q: Optional[str] = None,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(require_security_or_admin),
):
    reports = ReportService.list_reports(
        db,
        current_user,
        skip=skip,
        limit=limit,
        status_filter=status_filter,
        building_id=building_id,
        team=team,
        priority=priority,
        assigned_to=assigned_to,
        unassigned=unassigned,
        overdue=overdue,
        anonymous=anonymous,
        q=q,
    )
    return [ReportService.to_response_dict(r, current_user) for r in reports]


@router.get("/team/members")
def get_team_members(
    team: Optional[str] = None,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(require_security_or_admin),
):
    target_team = team if (current_user.role == "admin" and team) else current_user.team
    query = db.query(User).filter(User.role == "security", User.isActive == True)
    if target_team:
        query = query.filter(User.team == target_team)
    members = query.all()

    result = []
    for m in members:
        open_count = (
            db.query(func.count(Report.reportId))
            .filter(
                Report.assignedToId == m.userId,
                Report.status.notin_(["Resolved", "Rejected"]),
            )
            .scalar()
            or 0
        )
        result.append(
            {
                "userId": m.userId,
                "name": m.email or m.userId,
                "team": m.team,
                "isTeamSupervisor": bool(m.isTeamSupervisor),
                "openReportsCount": open_count,
            }
        )
    return result


@router.post("/reports/{report_id}/assign", response_model=ReportResponse)
def assign_report(
    report_id: str,
    payload: ReportAssignRequest,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(require_security_or_admin),
):
    report = ReportService.assign_report(
        db,
        report_id=report_id,
        assigned_to_id=payload.assignedToId,
        priority=payload.priority.value if payload.priority else None,
        current_user=current_user,
    )
    return ReportService.to_response_dict(report, current_user)


@router.patch("/reports/{report_id}/team", response_model=ReportResponse)
def change_report_team(
    report_id: str,
    payload: ReportTeamUpdate,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(require_security_or_admin),
):
    report = ReportService.change_report_team(db, report_id, payload.team, current_user)
    return ReportService.to_response_dict(report, current_user)


@router.get("/reports/{report_id}", response_model=ReportResponse)
def get_security_report_detail(
    report_id: str,
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(require_security_or_admin),
):
    report = ReportService.get_report(db, report_id, current_user)
    return ReportService.to_response_dict(report, current_user)


@router.get("/dashboard/stats")
def get_security_dashboard_stats(
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(require_security_or_admin),
):
    base_query = db.query(Report)
    if current_user.role == "security":
        base_query = base_query.filter(Report.team == current_user.team)

    counts = {}
    for st in REPORT_STATUSES:
        counts[st] = base_query.filter(Report.status == st).count()

    by_priority = {}
    for pr in REPORT_PRIORITIES:
        by_priority[pr] = base_query.filter(Report.priority == pr).count()

    cutoff = datetime.now(timezone.utc).replace(tzinfo=None) - timedelta(hours=48)
    overdue_count = base_query.filter(
        Report.status.notin_(["Resolved", "Rejected"]),
        Report.createdAt <= cutoff,
    ).count()

    teams_to_show = SECURITY_TEAMS if current_user.role == "admin" else ([current_user.team] if current_user.team else [])
    by_team = []
    for t in teams_to_show:
        tq = db.query(Report).filter(Report.team == t)
        by_team.append(
            {
                "team": t,
                "count": tq.count(),
                "overdueCount": tq.filter(
                    Report.status.notin_(["Resolved", "Rejected"]),
                    Report.createdAt <= cutoff,
                ).count(),
            }
        )

    return {
        "counts": counts,
        "byTeam": by_team,
        "byPriority": by_priority,
        "overdueCount": overdue_count,
    }


@router.get("/location/name")
def reverse_geocode_location(
    lat: float,
    lon: float,
    current_user: User = Depends(require_security_or_admin),
):
    try:
        resp = requests.get(
            "https://nominatim.openstreetmap.org/reverse",
            params={"lat": lat, "lon": lon, "format": "json", "accept-language": "ar"},
            headers={"User-Agent": "HTI_Reporting_Server/1.0"},
            timeout=5,
        )
        if resp.status_code == 200:
            data = resp.json()
            return {"display_name": data.get("display_name", "")}
    except Exception:
        pass
    return {"display_name": f"{lat:.5f}, {lon:.5f}"}

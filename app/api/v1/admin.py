from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session
import csv
import io
from typing import List

from app.api.v1.auth import get_current_user
from app.core.database import get_db_analytics , get_db_ops
from app.services.analytics_service import AnalyticsService
from app.schemas.analytics import DashboardStatsResponse , MonthlyCategoryCount , CategoryStatusStats , StatusCountStats     
from app.models.user import User

from datetime import datetime, timedelta, timezone
from app.core.constants import REPORT_STATUSES, SECURITY_TEAMS
from app.models.building import Building
from app.models.report import Report
from app.services.report_service import ReportService

router = APIRouter()


def require_admin(current_user: User = Depends(get_current_user)) -> User:
    if current_user.role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin privileges required",
        )
    return current_user

@router.get(
    "/dashboard/stats",
    response_model=DashboardStatsResponse,
    summary="Get Admin Dashboard KPIs"
)
def get_dashboard_stats(
    db: Session = Depends(get_db_analytics),
    current_user: User = Depends(get_current_user)

):
    """
    Get high-level statistics for the admin dashboard.
    Read-only query from the Analytics Database.
    """
    try:
        return AnalyticsService.get_dashboard_stats(db)
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to get dashboard stats: {str(e)}"
        )

@router.get(
    "/analytics/export",
    summary="Export data to CSV"
)
def export_analytics_csv(
    db: Session = Depends(get_db_analytics),
    current_user: User = Depends(get_current_user)

):
    """Download a CSV file of recent reports for offline analysis"""
    try:
        data = AnalyticsService.export_csv_data(db)
        
        stream = io.StringIO()
        csv_writer = csv.writer(stream)
        
        csv_writer.writerow([
            "ReportId", "Title", "Status", "Category", 
            "Confidence", "IsAnonymous", "CreatedAt"
        ])
        
        for row in data:
            csv_writer.writerow([
                row.reportId,
                row.title,
                row.status,
                row.categoryId,
                row.aiConfidence,
                row.isAnonymous,
                row.createdAt
            ])
        
        stream.seek(0)
        
        return StreamingResponse(
            iter([stream.getvalue()]),
            media_type="text/csv",
            headers={
                "Content-Disposition": "attachment; filename=hti_analytics_export.csv"
            }
        )
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to export CSV: {str(e)}"
        )

@router.get(
    "/dashboard/cold/monthly-category-breakdown",
    summary="monthly category stats"
)
def get_cold_monthly_breakdown(
    db: Session = Depends(get_db_analytics),
    current_user: User = Depends(get_current_user)

):
    try:
        rows = AnalyticsService.get_cold_monthly_category_breakdown(db)


        data = [
            MonthlyCategoryCount(
                year=row.report_year,
                month=row.report_month,
                category=row.categoryId,
                count=row.count
            )
            for row in rows
        ]

        return data
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to fetch cold monthly breakdown: {str(e)}"
        )

@router.get(
    "/dashboard/hot/monthly-category-breakdown",
    summary="category stats for the past three months"
)
def get_hot_monthly_breakdown(
    db: Session = Depends(get_db_analytics),
    current_user: User = Depends(get_current_user)

):
    try:
        rows = AnalyticsService.get_hot_monthly_category_breakdown(db)

        # map each tuple to a Pydantic object
        data = [
            MonthlyCategoryCount(
                year=row.report_year,
                month=row.report_month,
                category=row.categoryId,
                count=row.count
            )
            for row in rows
        ]
        return data
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to fetch hot monthly breakdown: {str(e)}"
        )

@router.get(
"/dashboard/hot/categorycount",
 response_model=CategoryStatusStats
 )

def get_hot_reports_matrix(db: Session = Depends(get_db_analytics),current_user: User = Depends(get_current_user)):
    """
    Get the status breakdown per category for ACTIVE (Hot) reports.
    Used for real-time operational dashboards.
    """
    try:
        data = AnalyticsService.get_hot_stats_matrix(db)
        return CategoryStatusStats(matrix=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching hot matrix: {str(e)}")

@router.get(
    "/dashboard/cold/categorycount",
     response_model=CategoryStatusStats
     )
def get_cold_reports_matrix(db: Session = Depends(get_db_analytics),current_user: User = Depends(get_current_user)):
    """
    Get the status breakdown per category for ARCHIVED (Cold) reports.
    Used for historical analysis.
    """
    try:
        data = AnalyticsService.get_cold_stats_matrix(db)
        return CategoryStatusStats(matrix=data)
    except Exception as e:
        # Fallback for if the cold table is missing or connection fails
        raise HTTPException(status_code=500, detail=f"Error fetching cold matrix: {str(e)}")


@router.get(
    "/dashboard/hot/statuscount",
     response_model=StatusCountStats)
def get_hot_status_counts(db: Session = Depends(get_db_analytics),current_user: User = Depends(get_current_user)):
    """
    Get total count of reports per status (Submitted, Resolved, etc.)
    from the ACTIVE database.
    """
    try:
        data = AnalyticsService.get_hot_status_counts(db)
        return StatusCountStats(counts=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get(
    "/dashboard/cold/statuscount",
     response_model=StatusCountStats)
def get_cold_status_counts(db: Session = Depends(get_db_analytics),current_user: User = Depends(get_current_user)):
    """
    Get total count of reports per status (Submitted, Resolved, etc.)
    from the ARCHIVED database.
    """
    try:
        data = AnalyticsService.get_cold_status_counts(db)
        return StatusCountStats(counts=data)
    except Exception as e:
        empty_data = {s: 0 for s in AnalyticsService.TARGET_STATUSES}
        return StatusCountStats(counts=empty_data)


@router.get("/dashboard/by-building", summary="Get report counts per building from Ops DB")
def get_dashboard_by_building(
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(require_admin),
):
    buildings = db.query(Building).filter(Building.isActive == True).order_by(Building.sortOrder.asc()).all()
    result = []
    for b in buildings:
        total = db.query(Report).filter(Report.buildingId == b.code).count()
        open_count = db.query(Report).filter(
            Report.buildingId == b.code,
            Report.status.notin_(["Resolved", "Rejected"]),
        ).count()
        result.append({
            "buildingId": b.code,
            "nameAr": b.nameAr,
            "nameEn": b.nameEn,
            "total": total,
            "openCount": open_count,
        })
    return result


@router.get("/dashboard/by-team", summary="Get report counts per team from Ops DB")
def get_dashboard_by_team(
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(require_admin),
):
    cutoff = datetime.now(timezone.utc).replace(tzinfo=None) - timedelta(hours=48)
    result = []
    for t in SECURITY_TEAMS:
        tq = db.query(Report).filter(Report.team == t)
        result.append({
            "team": t,
            "openCount": tq.filter(Report.status.notin_(["Resolved", "Rejected"])).count(),
            "assignedCount": tq.filter(Report.status == "Assigned").count(),
            "overdueCount": tq.filter(
                Report.status.notin_(["Resolved", "Rejected"]),
                Report.createdAt <= cutoff,
            ).count(),
            "resolvedCount": tq.filter(Report.status == "Resolved").count(),
        })
    return result


@router.get("/reports/overdue", summary="Get overdue reports (>48h open)")
def get_overdue_reports(
    db: Session = Depends(get_db_ops),
    current_user: User = Depends(require_admin),
):
    cutoff = datetime.now(timezone.utc).replace(tzinfo=None) - timedelta(hours=48)
    reports = (
        db.query(Report)
        .filter(
            Report.status.notin_(["Resolved", "Rejected"]),
            Report.createdAt <= cutoff,
        )
        .order_by(Report.createdAt.asc())
        .all()
    )
    return [ReportService.to_response_dict(r, current_user) for r in reports]

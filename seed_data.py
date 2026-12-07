"""
HTI Campus Reporting System — seed script
==========================================
Creates the demo accounts and a few sample reports.

Run inside the api container (from the repo root, which is mounted at /app):

    docker compose -f docker-compose.local.yml exec api python /app/seed_data.py

It is idempotent: running it twice will not duplicate anything.
"""

import hashlib
import sys
import uuid

from app.core.constants import BUILDINGS, CATEGORY_TEAM
from app.core.database import SessionLocalOps
from app.core.security import hash_password
from app.models.building import Building
from app.models.report import Report
from app.models.user import User


def hash_university_id(university_id: str) -> str:
    return hashlib.sha256(university_id.strip().encode()).hexdigest()


# (universityId, password, role, team, isTeamSupervisor, department)
SEED_USERS = [
    ("20240001", "Student@123", "student", None, False, "هندسة كهربائية وكيميائية"),
    ("20240000", "Admin@123", "admin", None, False, "إدارة المعهد"),
    ("20249901", "Team@123", "security", "security", True, "الأمن"),
    ("20249902", "Team@123", "security", "maintenance", True, "الصيانة"),
    ("20249903", "Team@123", "security", "cleaning", True, "النظافة"),
    ("20249904", "Team@123", "security", "medical", True, "الطبي"),
    ("20249911", "Team@123", "security", "maintenance", False, "الصيانة"),
]


def seed_buildings(db):
    added = 0
    for b in BUILDINGS:
        if db.query(Building).filter(Building.code == b["code"]).first():
            continue
        db.add(Building(**b))
        added += 1
    db.commit()
    print(f"  buildings: {added} added, {len(BUILDINGS) - added} already there")
    return added


def seed_users(db):
    added = 0
    for uid, password, role, team, is_supervisor, department in SEED_USERS:
        hashed = hash_university_id(uid)
        existing = db.query(User).filter(User.hashedUniversityId == hashed).first()
        if existing:
            # keep the password in sync in case it was changed by hand
            existing.passwordHash = hash_password(password)
            existing.role = role
            existing.team = team
            existing.isTeamSupervisor = is_supervisor
            existing.accountStatus = "active"
            existing.isActive = True
            db.commit()
            continue

        db.add(
            User(
                userId=f"user-{uuid.uuid4()}",
                hashedUniversityId=hashed,
                passwordHash=hash_password(password),
                role=role,
                team=team,
                isTeamSupervisor=is_supervisor,
                department=department,
                isAnonymous=False,
                isActive=True,
                accountStatus="active",
            )
        )
        added += 1
    db.commit()
    print(f"  users: {added} added, {len(SEED_USERS) - added} updated")
    return added


def get_user(db, uid):
    return db.query(User).filter(User.hashedUniversityId == hash_university_id(uid)).first()


def seed_reports(db):
    student = get_user(db, "20240001")
    maintenance_sup = get_user(db, "20249902")

    samples = [
        {
            "reportId": "report-seed-0001",
            "userId": student.userId if student else None,
            "buildingId": "C",
            "title": "عطل في لوحة الكهرباء بالمعمل",
            "descriptionText": "لوحة الكهرباء في معمل C-102 بتفصل كل شوية، وريحة شياط واضحة.",
            "categoryId": "maintenance_faults",
            "priority": "high",
            "status": "Assigned",
            "assignedToId": maintenance_sup.userId if maintenance_sup else None,
            "isAnonymous": False,
        },
        {
            "reportId": "report-seed-0002",
            "userId": student.userId if student else None,
            "buildingId": "M",
            "title": "الشبكة واقعة في قاعة الكمبيوتر",
            "descriptionText": "الواي فاي مش شغال في قاعة M-2 من الصبح، والمحاضرات بتتأثر.",
            "categoryId": "network_it",
            "priority": "normal",
            "status": "InProgress",
            "assignedToId": maintenance_sup.userId if maintenance_sup else None,
            "isAnonymous": False,
        },
        {
            "reportId": "report-seed-0003",
            "userId": None,
            "buildingId": "GM",
            "title": "نظافة صالة الجيم",
            "descriptionText": "الصالة محتاجة تنظيف بعد استخدام الصبح.",
            "categoryId": "cleanliness",
            "priority": "low",
            "status": "Submitted",
            "assignedToId": None,
            "isAnonymous": True,
        },
    ]

    added = 0
    for s in samples:
        if db.query(Report).filter(Report.reportId == s["reportId"]).first():
            continue
        s = dict(s)
        s["team"] = CATEGORY_TEAM.get(s["categoryId"], "security")
        db.add(Report(**s))
        added += 1
    db.commit()
    print(f"  reports: {added} added, {len(samples) - added} already there")
    return added


def main():
    db = SessionLocalOps()
    try:
        print("Seeding HTI operations database...")
        seed_buildings(db)
        seed_users(db)
        seed_reports(db)
        print("")
        print("Done. Demo logins:")
        for uid, password, role, team, is_supervisor, _ in SEED_USERS:
            label = team or role
            if is_supervisor:
                label += " (supervisor)"
            print(f"  {uid} / {password}   -> {role}, {label}")
    finally:
        db.close()


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:  # noqa: BLE001
        print(f"Seed failed: {exc}", file=sys.stderr)
        raise

UNIVERSITY_NAME_AR = "المعهد العالي التكنولوجي بالعاشر من رمضان"
UNIVERSITY_NAME_EN = "Higher Technological Institute, 10th of Ramadan"
UNIVERSITY_SHORT = "HTI"
DEFAULT_INSTITUTION = "HTI"

ROLES = ("student", "security", "admin")
SECURITY_TEAMS = ("security", "maintenance", "cleaning", "medical")
TEAM_LABELS_AR = {
    "security": "الأمن",
    "maintenance": "الصيانة",
    "cleaning": "النظافة",
    "medical": "الطبي",
}

REPORT_STATUSES = (
    "Submitted",
    "UnderReview",
    "Assigned",
    "InProgress",
    "Resolved",
    "Rejected",
    "ReturnedToReporter",
)
STATUS_LABELS_AR = {
    "Submitted": "تم الإرسال",
    "UnderReview": "قيد المراجعة",
    "Assigned": "تم الإسناد",
    "InProgress": "جاري التنفيذ",
    "Resolved": "تم الحل",
    "Rejected": "مرفوض",
    "ReturnedToReporter": "معاد للتعديل",
}

REPORT_PRIORITIES = ("low", "normal", "high", "urgent")
PRIORITY_LABELS_AR = {
    "low": "منخفضة",
    "normal": "عادية",
    "high": "عالية",
    "urgent": "عاجلة",
}

REPORT_CATEGORIES = (
    "security_safety",
    "conduct_violations",
    "bullying_harassment",
    "maintenance_faults",
    "cleanliness",
    "utilities",
    "halls_facilities",
    "network_it",
    "transport_waiting",
    "medical_emergency",
    "admin_complaints",
)
CATEGORY_LABELS_AR = {
    "security_safety": "أمن وسلامة",
    "conduct_violations": "سلوك ومخالفات",
    "bullying_harassment": "تنمّر أو تحرّش",
    "maintenance_faults": "صيانة وأعطال",
    "cleanliness": "نظافة",
    "utilities": "كهرباء ومياه",
    "halls_facilities": "قاعات ومرافق",
    "network_it": "شبكة وتكنولوجيا",
    "transport_waiting": "مواصلات وانتظار",
    "medical_emergency": "طبي وإسعاف",
    "admin_complaints": "شكاوى إدارية",
}

# الفئة -> الفريق المسؤول (مصدر الحقيقة الوحيد للتوجيه)
CATEGORY_TEAM = {
    "security_safety": "security",
    "conduct_violations": "security",
    "bullying_harassment": "security",
    "admin_complaints": "security",
    "transport_waiting": "security",
    "maintenance_faults": "maintenance",
    "utilities": "maintenance",
    "halls_facilities": "maintenance",
    "network_it": "maintenance",
    "cleanliness": "cleaning",
    "medical_emergency": "medical",
}

BUILDINGS = (
    {"code": "C", "nameAr": "مبنى C", "nameEn": "Building C", "facultyAr": "هندسة كهربائية وكيميائية", "facultyEn": "Electrical & Chemical Engineering", "isAcademic": True, "sortOrder": 1},
    {"code": "R", "nameAr": "مبنى R", "nameEn": "Building R", "facultyAr": "هندسة ميكانيكية وميكاترونيكس", "facultyEn": "Mechanical & Mechatronics Engineering", "isAcademic": True, "sortOrder": 2},
    {"code": "D", "nameAr": "مبنى D", "nameEn": "Building D", "facultyAr": "هندسة مدنية", "facultyEn": "Civil Engineering", "isAcademic": True, "sortOrder": 3},
    {"code": "G", "nameAr": "مبنى G", "nameEn": "Building G", "facultyAr": "هندسة معمارية", "facultyEn": "Architecture", "isAcademic": True, "sortOrder": 4},
    {"code": "S", "nameAr": "مبنى S", "nameEn": "Building S", "facultyAr": "علوم أساسية", "facultyEn": "Basic Sciences", "isAcademic": True, "sortOrder": 5},
    {"code": "H", "nameAr": "مبنى H", "nameEn": "Building H", "facultyAr": "الهندسة الطبية", "facultyEn": "Biomedical Engineering", "isAcademic": True, "sortOrder": 6},
    {"code": "E", "nameAr": "مبنى E", "nameEn": "Building E", "facultyAr": "إدارة أعمال", "facultyEn": "Business Administration", "isAcademic": True, "sortOrder": 7},
    {"code": "GM", "nameAr": "صالة الجيم", "nameEn": "Gym Hall", "facultyAr": "خدمات ورياضة", "facultyEn": "Sports & Services", "isAcademic": False, "sortOrder": 8},
    {"code": "M", "nameAr": "مبنى M", "nameEn": "Building M", "facultyAr": "علوم حاسب", "facultyEn": "Computer Science", "isAcademic": True, "sortOrder": 9},
    {"code": "DEAN", "nameAr": "مبنى العميد", "nameEn": "Dean's Building", "facultyAr": "إدارة المعهد", "facultyEn": "Institute Administration", "isAcademic": False, "sortOrder": 10},
)

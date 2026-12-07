class Building {
  final String code, nameAr, nameEn;
  final String? facultyAr, facultyEn;
  final bool isAcademic;
  final int sortOrder;
  const Building({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    this.facultyAr,
    this.facultyEn,
    this.isAcademic = true,
    this.sortOrder = 0,
  });

  factory Building.fromJson(Map<String, dynamic> j) => Building(
        code: j['code'] ?? '',
        nameAr: j['nameAr'] ?? '',
        nameEn: j['nameEn'] ?? '',
        facultyAr: j['facultyAr'],
        facultyEn: j['facultyEn'],
        isAcademic: j['isAcademic'] ?? true,
        sortOrder: j['sortOrder'] ?? 0,
      );

  static const fallback = <Building>[
    Building(code: 'C', nameAr: 'مبنى C', nameEn: 'Building C', facultyAr: 'هندسة كهربائية وكيميائية', facultyEn: 'Electrical & Chemical Engineering', sortOrder: 1),
    Building(code: 'R', nameAr: 'مبنى R', nameEn: 'Building R', facultyAr: 'هندسة ميكانيكية وميكاترونيكس', facultyEn: 'Mechanical & Mechatronics Engineering', sortOrder: 2),
    Building(code: 'D', nameAr: 'مبنى D', nameEn: 'Building D', facultyAr: 'هندسة مدنية', facultyEn: 'Civil Engineering', sortOrder: 3),
    Building(code: 'G', nameAr: 'مبنى G', nameEn: 'Building G', facultyAr: 'هندسة معمارية', facultyEn: 'Architecture', sortOrder: 4),
    Building(code: 'S', nameAr: 'مبنى S', nameEn: 'Building S', facultyAr: 'علوم أساسية', facultyEn: 'Basic Sciences', sortOrder: 5),
    Building(code: 'H', nameAr: 'مبنى H', nameEn: 'Building H', facultyAr: 'الهندسة الطبية', facultyEn: 'Biomedical Engineering', sortOrder: 6),
    Building(code: 'E', nameAr: 'مبنى E', nameEn: 'Building E', facultyAr: 'إدارة أعمال', facultyEn: 'Business Administration', sortOrder: 7),
    Building(code: 'GM', nameAr: 'صالة الجيم', nameEn: 'Gym Hall', facultyAr: 'خدمات ورياضة', facultyEn: 'Sports & Services', isAcademic: false, sortOrder: 8),
    Building(code: 'M', nameAr: 'مبنى M', nameEn: 'Building M', facultyAr: 'علوم حاسب', facultyEn: 'Computer Science', sortOrder: 9),
    Building(code: 'DEAN', nameAr: 'مبنى العميد', nameEn: "Dean's Building", facultyAr: 'إدارة المعهد', facultyEn: 'Institute Administration', isAcademic: false, sortOrder: 10),
  ];
}

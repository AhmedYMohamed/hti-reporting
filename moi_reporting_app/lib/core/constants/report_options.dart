class ReportOptions {
  ReportOptions._();
  static const statuses = [
    'Submitted',
    'UnderReview',
    'Assigned',
    'InProgress',
    'Resolved',
    'Rejected',
    'ReturnedToReporter',
  ];
  static const statusAr = {
    'Submitted': 'تم الإرسال',
    'UnderReview': 'قيد المراجعة',
    'Assigned': 'تم الإسناد',
    'InProgress': 'جاري التنفيذ',
    'Resolved': 'تم الحل',
    'Rejected': 'مرفوض',
    'ReturnedToReporter': 'معاد للتعديل',
  };
  static const priorities = ['low', 'normal', 'high', 'urgent'];
  static const priorityAr = {'low': 'منخفضة', 'normal': 'عادية', 'high': 'عالية', 'urgent': 'عاجلة'};
  static const categories = [
    'security_safety',
    'conduct_violations',
    'bullying_harassment',
    'maintenance_faults',
    'cleanliness',
    'utilities',
    'halls_facilities',
    'network_it',
    'transport_waiting',
    'medical_emergency',
    'admin_complaints',
  ];
  static const categoryAr = {
    'security_safety': 'أمن وسلامة',
    'conduct_violations': 'سلوك ومخالفات',
    'bullying_harassment': 'تنمّر أو تحرّش',
    'maintenance_faults': 'صيانة وأعطال',
    'cleanliness': 'نظافة',
    'utilities': 'كهرباء ومياه',
    'halls_facilities': 'قاعات ومرافق',
    'network_it': 'شبكة وتكنولوجيا',
    'transport_waiting': 'مواصلات وانتظار',
    'medical_emergency': 'طبي وإسعاف',
    'admin_complaints': 'شكاوى إدارية',
  };
  static const teams = ['security', 'maintenance', 'cleaning', 'medical'];
  static const teamAr = {'security': 'الأمن', 'maintenance': 'الصيانة', 'cleaning': 'النظافة', 'medical': 'الطبي'};
  static const categoryTeam = {
    'security_safety': 'security',
    'conduct_violations': 'security',
    'bullying_harassment': 'security',
    'admin_complaints': 'security',
    'transport_waiting': 'security',
    'maintenance_faults': 'maintenance',
    'utilities': 'maintenance',
    'halls_facilities': 'maintenance',
    'network_it': 'maintenance',
    'cleanliness': 'cleaning',
    'medical_emergency': 'medical',
  };
  static const allowedNext = {
    'Submitted': ['UnderReview', 'Assigned', 'Rejected'],
    'UnderReview': ['Assigned', 'Rejected', 'ReturnedToReporter'],
    'Assigned': ['InProgress', 'Rejected'],
    'InProgress': ['Resolved', 'Rejected'],
    'ReturnedToReporter': ['Submitted'],
  };
}

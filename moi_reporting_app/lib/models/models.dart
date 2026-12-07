import '../services/report_service.dart';

/// Ø­Ø³Ø§Ø¨ Ù…Ø³ØªØ®Ø¯Ù… ÙÙŠ Ù†Ø¸Ø§Ù… Ø¨Ù„Ø§ØºØ§Øª Ø§Ù„Ù…Ø¹Ù‡Ø¯ Ø§Ù„Ø¹Ø§Ù„ÙŠ Ø§Ù„ØªÙƒÙ†ÙˆÙ„ÙˆØ¬ÙŠ Ø¨Ø§Ù„Ø¹Ø§Ø´Ø± Ù…Ù† Ø±Ù…Ø¶Ø§Ù†.
class UserModel {
  final String userId;
  final String? universityId;
  final String? email;
  final String? phoneNumber;
  final String role;
  final String? team;
  final String? department;
  final bool isTeamSupervisor;
  final String accountStatus;
  final String? universityCardUrl;
  final String? rejectionReason;
  final bool isAnonymous;
  final bool isActive;
  final DateTime? createdAt;

  UserModel({
    required this.userId,
    this.universityId,
    this.email,
    this.phoneNumber,
    required this.role,
    this.team,
    this.department,
    this.isTeamSupervisor = false,
    this.accountStatus = 'pending',
    this.universityCardUrl,
    this.rejectionReason,
    this.isAnonymous = false,
    this.isActive = true,
    this.createdAt,
  });

  bool get isPending => accountStatus == 'pending';
  bool get isRejected => accountStatus == 'rejected';
  bool get isDisabled => accountStatus == 'disabled';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: (json['userId'] ?? json['user_id'] ?? '').toString(),
      universityId: (json['universityId'] ?? json['university_id'])?.toString(),
      email: json['email'] as String?,
      phoneNumber: (json['phoneNumber'] ?? json['phone_number']) as String?,
      role: (json['role'] ?? 'student').toString(),
      team: json['team'] as String?,
      department: json['department'] as String?,
      isTeamSupervisor:
          (json['isTeamSupervisor'] ?? json['is_team_supervisor'] ?? false) == true,
      accountStatus:
          (json['accountStatus'] ?? json['account_status'] ?? 'pending').toString(),
      universityCardUrl:
          (json['universityCardUrl'] ?? json['university_card_url']) as String?,
      rejectionReason:
          (json['rejectionReason'] ?? json['rejection_reason']) as String?,
      isAnonymous: (json['isAnonymous'] ?? json['is_anonymous'] ?? false) == true,
      isActive: (json['isActive'] ?? json['is_active'] ?? true) == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class ReportModel {
  final String reportId;
  final String title;
  final String descriptionText;
  final String status;
  final String? categoryId;
  final String buildingId;
  final String? buildingName;
  final String? locationDetail;
  final String? location;
  final String priority;
  final String team;
  final String? assignedToId;
  final bool isAnonymous;
  final String? securityNote;
  final String? transcribedVoiceText;
  final String? reporterName;
  final double? latitude;
  final double? longitude;
  final int hoursOpen;
  final bool isOverdue;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<AttachmentModel> attachments;

  ReportModel({
    required this.reportId,
    required this.title,
    required this.descriptionText,
    required this.status,
    this.categoryId,
    required this.buildingId,
    this.buildingName,
    this.locationDetail,
    this.location,
    this.priority = 'normal',
    this.team = 'security',
    this.assignedToId,
    this.isAnonymous = false,
    this.securityNote,
    this.transcribedVoiceText,
    this.reporterName,
    this.latitude,
    this.longitude,
    this.hoursOpen = 0,
    this.isOverdue = false,
    required this.createdAt,
    this.updatedAt,
    this.attachments = const [],
  });

  /// Ø§Ø³Ù… Ù‚Ø¯ÙŠÙ… ÙƒØ§Ù† Ù…Ø³ØªØ®Ø¯Ù…Ø§Ù‹ ÙÙŠ Ø§Ù„Ø´Ø§Ø´Ø§Øª â€” ÙŠØ´ÙŠØ± Ø§Ù„Ø¢Ù† Ø¥Ù„Ù‰ Ù…Ù„Ø§Ø­Ø¸Ø© Ø§Ù„Ø£Ù…Ù†.
  String? get officerNote => securityNote;

  /// Ø§Ø³Ù… Ù‚Ø¯ÙŠÙ… ÙƒØ§Ù† Ù…Ø³ØªØ®Ø¯Ù…Ø§Ù‹ ÙÙŠ Ø§Ù„Ø´Ø§Ø´Ø§Øª â€” Ø§Ù„Ù…Ù„Ø§Ø­Ø¸Ø© Ù‡ÙŠ Ù†ÙØ³Ù‡Ø§ securityNote.
  String? get lawyerFeedback => null;

  /// Ø§Ù„Ø¨Ù„Ø§Øº Ø¹Ø§Ø¯ Ù„Ù„Ø·Ø§Ù„Ø¨ Ù„Ù„ØªØ¹Ø¯ÙŠÙ„.
  bool get isReturned => status == 'ReturnedToReporter';

  bool get isClosed => status == 'Resolved' || status == 'Rejected';

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      reportId: (json['reportId'] ?? json['report_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      descriptionText:
          (json['descriptionText'] ?? json['description_text'] ?? '').toString(),
      status: (json['status'] ?? 'Submitted').toString(),
      categoryId: (json['categoryId'] ?? json['category_id'])?.toString(),
      buildingId: (json['buildingId'] ?? json['building_id'] ?? '').toString(),
      buildingName: (json['buildingName'] ?? json['building_name']) as String?,
      locationDetail:
          (json['locationDetail'] ?? json['location_detail']) as String?,
      location: json['location'] as String?,
      priority: (json['priority'] ?? 'normal').toString(),
      team: (json['team'] ?? 'security').toString(),
      assignedToId: (json['assignedToId'] ?? json['assigned_to_id']) as String?,
      isAnonymous: (json['isAnonymous'] ?? json['is_anonymous'] ?? false) == true,
      securityNote: (json['securityNote'] ?? json['security_note']) as String?,
      transcribedVoiceText:
          (json['transcribedVoiceText'] ?? json['transcribed_voice_text'])
              as String?,
      reporterName: (json['reporterName'] ?? json['reporter_name']) as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      hoursOpen: (json['hoursOpen'] as num?)?.toInt() ?? 0,
      isOverdue: (json['isOverdue'] as bool?) ?? false,
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
      attachments: (json['attachments'] as List? ?? const [])
          .whereType<Map>()
          .map((a) => AttachmentModel.fromJson(Map<String, dynamic>.from(a)))
          .toList(),
    );
  }
}

class AttachmentModel {
  final String attachmentId;
  final String reportId;
  final String blobStorageUri;
  final String? downloadUrl;
  final String mimeType;
  final String fileType;
  final int fileSizeBytes;

  AttachmentModel({
    required this.attachmentId,
    this.reportId = '',
    required this.blobStorageUri,
    this.downloadUrl,
    this.mimeType = 'application/octet-stream',
    required this.fileType,
    this.fileSizeBytes = 0,
  });

  /// Ø§Ù„Ø±Ø§Ø¨Ø· Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ù„Ù„Ø¹Ø±Ø¶ Ø£Ùˆ Ø§Ù„ØªÙ†Ø²ÙŠÙ„: ÙŠÙØ¶Ù‘Ù„ downloadUrl (SAS) Ø«Ù… blobStorageUriØŒ
  /// ÙˆÙŠØ­ÙˆÙ‘Ù„ Ø§Ù„Ù…Ø³Ø§Ø±Ø§Øª Ø§Ù„Ù†Ø³Ø¨ÙŠØ© (Ù…Ø«Ù„ /local_storage/...) Ø¥Ù„Ù‰ Ø±Ø§Ø¨Ø· ÙƒØ§Ù…Ù„ Ø¹Ù„Ù‰ Ø§Ù„Ø³ÙŠØ±ÙØ±.
  String get displayUrl {
    final raw = (downloadUrl != null && downloadUrl!.trim().isNotEmpty)
        ? downloadUrl!.trim()
        : blobStorageUri.trim();
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') ||
        raw.startsWith('https://') ||
        raw.startsWith('blob:')) {
      return raw;
    }
    final base = ReportService.baseUrl.endsWith('/')
        ? ReportService.baseUrl.substring(0, ReportService.baseUrl.length - 1)
        : ReportService.baseUrl;
    final path = raw.startsWith('/') ? raw : '/$raw';
    return '$base$path';
  }

  factory AttachmentModel.fromJson(Map<String, dynamic> json) {
    return AttachmentModel(
      attachmentId: (json['attachmentId'] ?? json['attachment_id'] ?? '').toString(),
      reportId: (json['reportId'] ?? json['report_id'] ?? '').toString(),
      blobStorageUri:
          (json['blobStorageUri'] ?? json['blob_storage_uri'] ?? '').toString(),
      downloadUrl: (json['downloadUrl'] ?? json['download_url']) as String?,
      mimeType: (json['mimeType'] ?? json['mime_type'] ?? 'application/octet-stream')
          .toString(),
      fileType: (json['fileType'] ?? json['file_type'] ?? 'document').toString(),
      fileSizeBytes:
          ((json['fileSizeBytes'] ?? json['file_size_bytes']) as num?)?.toInt() ?? 0,
    );
  }
}

class ReportMessageModel {
  final String messageId;
  final String reportId;
  final String senderId;
  final String senderRole;
  final String messageText;
  final DateTime createdAt;

  ReportMessageModel({
    required this.messageId,
    required this.reportId,
    required this.senderId,
    required this.senderRole,
    required this.messageText,
    required this.createdAt,
  });

  bool get isFromSecurity => senderRole == 'security' || senderRole == 'admin';

  factory ReportMessageModel.fromJson(Map<String, dynamic> json) {
    return ReportMessageModel(
      messageId: (json['messageId'] ?? json['message_id'] ?? '').toString(),
      reportId: (json['reportId'] ?? json['report_id'] ?? '').toString(),
      senderId: (json['senderId'] ?? json['sender_id'] ?? '').toString(),
      senderRole: (json['senderRole'] ?? json['sender_role'] ?? '').toString(),
      messageText: (json['messageText'] ?? json['message_text'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

class StatusHistoryModel {
  final String statusHistoryId;
  final String reportId;
  final String? fromStatus;
  final String toStatus;
  final String? changedById;
  final String? note;
  final DateTime createdAt;

  StatusHistoryModel({
    required this.statusHistoryId,
    required this.reportId,
    this.fromStatus,
    required this.toStatus,
    this.changedById,
    this.note,
    required this.createdAt,
  });

  factory StatusHistoryModel.fromJson(Map<String, dynamic> json) {
    return StatusHistoryModel(
      statusHistoryId:
          (json['statusHistoryId'] ?? json['status_history_id'] ?? '').toString(),
      reportId: (json['reportId'] ?? json['report_id'] ?? '').toString(),
      fromStatus: (json['fromStatus'] ?? json['from_status']) as String?,
      toStatus: (json['toStatus'] ?? json['to_status'] ?? '').toString(),
      changedById: (json['changedById'] ?? json['changed_by_id']) as String?,
      note: json['note'] as String?,
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
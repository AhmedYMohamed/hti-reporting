import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../core/constants/report_options.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/hti_chip.dart';
import '../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/security_service.dart';
import '../widgets/language_switcher_button.dart';
import '../widgets/smart_network_image/smart_network_image.dart';

class OfficerReportDetailsScreen extends StatefulWidget {
  final String reportId;
  const OfficerReportDetailsScreen({super.key, required this.reportId});

  @override
  State<OfficerReportDetailsScreen> createState() =>
      _OfficerReportDetailsScreenState();
}

class _OfficerReportDetailsScreenState
    extends State<OfficerReportDetailsScreen> {
  final OfficerService _officerService = OfficerService();
  String _selectedStatus = 'InProgress';
  final _noteController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isAssigning = false;
  Map<String, dynamic>? _report;
  bool _hasFetched = false;

  // المرفق المعروض في المعاينة
  int _selectedAttachmentIndex = 0;

  static const List<String> _statusOptions = [
    'Submitted',
    'InProgress',
    'Resolved',
    'Rejected',
  ];

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String ar, String en) => _isArabic ? ar : en;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      _hasFetched = true;
      _fetchReportDetails();
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _fetchReportDetails() async {
    final loc = AppLocalizations.of(context);
    try {
      final reportData =
          await _officerService.getReportDetails(widget.reportId);
      if (mounted) {
        setState(() {
          _report = reportData;
          _selectedStatus = reportData['status'] ?? 'InProgress';
          if (reportData['officerNote'] != null) {
            _noteController.text = reportData['officerNote'];
          }
          _selectedAttachmentIndex = 0;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${loc?.translate('failedToLoadReport') ?? _t('تعذر تحميل البلاغ', 'Failed to load report')}: $e',
            ),
            backgroundColor: AppTokens.danger,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _submitUpdate() async {
    final loc = AppLocalizations.of(context);
    setState(() => _isSubmitting = true);
    try {
      await _officerService.updateReportStatus(
          widget.reportId, _selectedStatus, _noteController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(loc?.translate('statusUpdatedSuccess') ??
              _t('تم تحديث الحالة', 'Status updated successfully!')),
          backgroundColor: AppTokens.success,
        ));
        await _fetchReportDetails();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              '${loc?.translate('updateFailed') ?? _t('تعذر التحديث', 'Update failed')}: $e'),
          backgroundColor: AppTokens.danger,
        ));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _resolveUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    final baseUrl = AuthService.baseUrl.endsWith('/')
        ? AuthService.baseUrl.substring(0, AuthService.baseUrl.length - 1)
        : AuthService.baseUrl;
    final path = url.startsWith('/') ? url : '/$url';
    return '$baseUrl$path';
  }

  String _statusLabel(String status) {
    if (_isArabic) return ReportOptions.statusAr[status] ?? status;
    switch (status) {
      case 'Submitted':
        return 'New';
      case 'UnderReview':
        return 'Under review';
      case 'Assigned':
        return 'Assigned';
      case 'InProgress':
        return 'In progress';
      case 'Resolved':
        return 'Resolved';
      case 'Rejected':
        return 'Rejected';
      case 'ReturnedToReporter':
        return 'Needs edit';
      default:
        return status;
    }
  }

  String _categoryLabel() {
    final categoryId = _report?['categoryId']?.toString();
    if (categoryId != null && categoryId.isNotEmpty) {
      if (_isArabic) {
        return ReportOptions.categoryAr[categoryId] ?? categoryId;
      }
      return AppLocalizations.of(context)?.translate('cat_$categoryId') ??
          categoryId;
    }
    return _report?['categoryName']?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final status = (_report?['status'] ?? 'Submitted').toString();

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(loc),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppTokens.blue600),
                    )
                  : _report == null
                      ? Center(
                          child: Text(
                            loc?.translate('reportNotFound') ??
                                _t('البلاغ مش موجود', 'Report not found.'),
                            style: const TextStyle(
                                color: AppTokens.textSecondary),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            AppTokens.s20,
                            AppTokens.s4,
                            AppTokens.s20,
                            AppTokens.s24,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildSummaryCard(status),
                              const SizedBox(height: AppTokens.s12),
                              _buildLocationCard(loc),
                              const SizedBox(height: AppTokens.s20),
                              _buildSectionTitle(
                                  loc?.translate('description') ??
                                      _t('الوصف', 'Description')),
                              const SizedBox(height: AppTokens.s8),
                              _buildDescriptionCard(),
                              const SizedBox(height: AppTokens.s20),
                              _buildSectionTitle(
                                  loc?.translate('evidence') ??
                                      _t('المرفقات', 'Evidence')),
                              const SizedBox(height: AppTokens.s8),
                              _buildEvidenceSection(loc),
                              const SizedBox(height: AppTokens.s20),
                              _buildSectionTitle(
                                  loc?.translate('updateStatus') ??
                                      _t('تغيير الحالة', 'Update status')),
                              const SizedBox(height: AppTokens.s12),
                              _buildStatusChips(),
                              const SizedBox(height: AppTokens.s16),
                              _buildNoteField(loc),
                              const SizedBox(height: AppTokens.s20),
                              _buildActions(loc),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations? loc) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s12,
        AppTokens.s12,
        AppTokens.s8,
      ),
      child: Row(
        children: [
          Pressable(
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              width: AppTokens.iconBox,
              height: AppTokens.iconBox,
              decoration: BoxDecoration(
                color: AppTokens.surface,
                borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                border: Border.all(color: AppTokens.line),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.arrow_back_rounded,
                  size: 20, color: AppTokens.text),
            ),
          ),
          const SizedBox(width: AppTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${loc?.translate('reportDetailsTitle') ?? _t('بلاغ', 'Report')} #${widget.reportId}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _t('تفاصيل البلاغ وتغيير الحالة',
                      'Report details and status'),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const LanguageSwitcherButton(
            backgroundColor: AppTokens.surface,
            textColor: AppTokens.text,
            iconColor: AppTokens.blue600,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppTokens.text,
      ),
    );
  }

  Widget _buildSummaryCard(String status) {
    final color = statusFg(status);
    final category = _categoryLabel();
    return Container(
      padding: const EdgeInsets.all(AppTokens.s16),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  (_report!['title'] ?? '').toString(),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.s8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.s8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTokens.radiusChip),
                ),
                child: Text(
                  _statusLabel(status),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (category.isNotEmpty) ...[
            const SizedBox(height: AppTokens.s8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.s8,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: AppTokens.iconBoxBg,
                borderRadius: BorderRadius.circular(AppTokens.radiusChip),
              ),
              child: Text(
                category,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.blue600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationCard(AppLocalizations? loc) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.s12),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppTokens.line),
      ),
      child: Row(
        children: [
          Container(
            width: AppTokens.iconBox,
            height: AppTokens.iconBox,
            decoration: BoxDecoration(
              color: AppTokens.iconBoxBg,
              borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.place_outlined,
                size: 20, color: AppTokens.blue600),
          ),
          const SizedBox(width: AppTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc?.translate('location') ?? _t('الموقع', 'Location'),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  (_report!['location'] ??
                          loc?.translate('locationUnknown') ??
                          _t('موقع غير معروف', 'Location unknown'))
                      .toString(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.text,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.s8),
          Pressable(
            onTap: _openMap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.s12,
                vertical: AppTokens.s8,
              ),
              decoration: BoxDecoration(
                color: AppTokens.bg,
                borderRadius: BorderRadius.circular(AppTokens.radiusField),
                border: Border.all(color: AppTokens.line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.map_outlined,
                      size: 15, color: AppTokens.blue600),
                  const SizedBox(width: 4),
                  Text(
                    _t('افتح الخريطة', 'Open map'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.blue600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openMap() async {
    final location = (_report?['location'] ?? '').toString();
    final Uri url =
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$location');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)
                    ?.translate('couldNotOpenMaps') ??
                _t('تعذر فتح الخرائط', 'Could not open maps')),
            backgroundColor: AppTokens.danger,
          ),
        );
      }
    }
  }

  Widget _buildDescriptionCard() {
    return Container(
      padding: const EdgeInsets.all(AppTokens.s16),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppTokens.line),
      ),
      child: Text(
        (_report!['descriptionText'] ?? '').toString(),
        style: const TextStyle(
          fontSize: 13.5,
          color: AppTokens.text,
          height: 1.9,
        ),
      ),
    );
  }

  Widget _buildStatusChips() {
    return Wrap(
      spacing: AppTokens.s8,
      runSpacing: AppTokens.s8,
      children: [
        for (final s in _statusOptions)
          HtiChip(
            label: _statusLabel(s),
            selected: _selectedStatus == s,
            onTap: () => setState(() => _selectedStatus = s),
          ),
      ],
    );
  }

  Widget _buildNoteField(AppLocalizations? loc) {
    return TextField(
      controller: _noteController,
      maxLines: 4,
      style: const TextStyle(fontSize: 13.5, height: 1.7),
      decoration: InputDecoration(
        hintText: loc?.translate('officerNotesHint') ??
            _t('ملاحظة داخلية (مش بتظهر للطالب)…',
                'Internal note (not shown to the student)…'),
        hintStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppTokens.textSecondary,
        ),
        filled: true,
        fillColor: AppTokens.surface,
        isDense: true,
        contentPadding: const EdgeInsets.all(AppTokens.s16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusField),
          borderSide: const BorderSide(color: AppTokens.line, width: 1.2),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusField),
          borderSide: const BorderSide(color: AppTokens.line, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusField),
          borderSide: const BorderSide(color: AppTokens.blue600, width: 1.8),
        ),
      ),
    );
  }

  Widget _buildActions(AppLocalizations? loc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pressable(
          onTap: _isSubmitting ? null : _submitUpdate,
          haptic: true,
          child: Container(
            height: AppTokens.buttonHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppTokens.primaryGradient,
              borderRadius: BorderRadius.circular(AppTokens.radiusButton),
              boxShadow: AppTokens.primaryBtnShadow,
            ),
            child: _isSubmitting
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5),
                  )
                : Text(
                    loc?.translate('submitUpdate') ??
                        _t('حفظ التحديث', 'Save update'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: AppTokens.s12),
        Pressable(
          onTap: _isAssigning ? null : _openAssignSheet,
          child: Container(
            height: AppTokens.buttonHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTokens.surface,
              borderRadius: BorderRadius.circular(AppTokens.radiusButton),
              border: Border.all(color: AppTokens.turquoise500, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_add_alt_1_outlined,
                    size: 18, color: AppTokens.turquoise500),
                const SizedBox(width: AppTokens.s8),
                Text(
                  _t('تعيين فرد أمن', 'Assign an officer'),
                  style: const TextStyle(
                    color: AppTokens.turquoise500,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openAssignSheet() async {
    setState(() => _isAssigning = true);
    List<dynamic> members = [];
    try {
      members = await _officerService.getTeamMembers();
    } catch (_) {
      members = [];
    }
    if (!mounted) return;
    setState(() => _isAssigning = false);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(AppTokens.s20),
        decoration: const BoxDecoration(
          color: AppTokens.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radiusSheet),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppTokens.s16),
                decoration: BoxDecoration(
                  color: AppTokens.line,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              _t('تعيين فرد أمن', 'Assign an officer'),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTokens.text,
              ),
            ),
            const SizedBox(height: AppTokens.s12),
            if (members.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppTokens.s20),
                child: Text(
                  _t('مفيش أعضاء فريق متاحين دلوقتي',
                      'No team members available right now'),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTokens.textSecondary,
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: members.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppTokens.s8),
                  itemBuilder: (context, index) {
                    final m = members[index] as Map<String, dynamic>;
                    final name = (m['fullName'] ??
                            m['name'] ??
                            m['userName'] ??
                            m['universityId'] ??
                            m['userId'] ??
                            '')
                        .toString();
                    final memberId =
                        (m['userId'] ?? m['id'] ?? m['memberId'] ?? '')
                            .toString();
                    final team = (m['team'] ?? '').toString();
                    return Pressable(
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        await _assign(memberId);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(AppTokens.s12),
                        decoration: BoxDecoration(
                          color: AppTokens.bg,
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusField),
                          border: Border.all(color: AppTokens.line),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AppTokens.iconBoxBg,
                                borderRadius: BorderRadius.circular(
                                    AppTokens.radiusIcon),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(Icons.person_outline_rounded,
                                  size: 18, color: AppTokens.blue600),
                            ),
                            const SizedBox(width: AppTokens.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name.isEmpty ? memberId : name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTokens.text,
                                    ),
                                  ),
                                  if (team.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      ReportOptions.teamAr[team] ?? team,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppTokens.textSecondary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _assign(String memberId) async {
    if (memberId.isEmpty) return;
    try {
      await _officerService.assignReport(widget.reportId, memberId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('تم تعيين البلاغ', 'Report assigned')),
            backgroundColor: AppTokens.success,
          ),
        );
        await _fetchReportDetails();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_t('تعذر التعيين', 'Assignment failed')}: $e'),
            backgroundColor: AppTokens.danger,
          ),
        );
      }
    }
  }

  Widget _buildEvidenceSection(AppLocalizations? loc) {
    final attachments = (_report!['attachments'] as List?) ?? [];

    if (attachments.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppTokens.s16),
        decoration: BoxDecoration(
          color: AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(color: AppTokens.line),
        ),
        child: Row(
          children: [
            const Icon(Icons.attachment_outlined,
                size: 18, color: AppTokens.textSecondary),
            const SizedBox(width: AppTokens.s8),
            Expanded(
              child: Text(
                loc?.translate('noEvidence') ??
                    _t('مفيش مرفقات على البلاغ', 'No evidence attached.'),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTokens.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final safeIndex = _selectedAttachmentIndex.clamp(0, attachments.length - 1);
    final selected = attachments[safeIndex] as Map<String, dynamic>;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          child: Container(
            color: AppTokens.navy900,
            constraints: const BoxConstraints(minHeight: 220, maxHeight: 340),
            child: _buildPreview(selected),
          ),
        ),
        const SizedBox(height: AppTokens.s12),
        if (attachments.length > 1)
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: attachments.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppTokens.s8),
              itemBuilder: (context, index) {
                final att = attachments[index] as Map<String, dynamic>;
                final bool isSelected = index == safeIndex;
                final bool isVideo = att['fileType'] == 'video';
                return Pressable(
                  onTap: () =>
                      setState(() => _selectedAttachmentIndex = index),
                  child: Container(
                    width: 56,
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(AppTokens.radiusIcon),
                      border: Border.all(
                        color: isSelected
                            ? AppTokens.blue600
                            : AppTokens.line,
                        width: isSelected ? 2 : 1.2,
                      ),
                      color: AppTokens.surface,
                    ),
                    child: Center(
                      child: Icon(
                        isVideo
                            ? Icons.videocam_outlined
                            : Icons.image_outlined,
                        size: 20,
                        color: isSelected
                            ? AppTokens.blue600
                            : AppTokens.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: AppTokens.s8),
        Text(
          '${loc?.translate('attachment') ?? _t('مرفق', 'Attachment')} ${safeIndex + 1} ${loc?.translate('of') ?? _t('من', 'of')} ${attachments.length} · ${selected['fileType'] ?? 'file'}',
          style: const TextStyle(
            fontSize: 11,
            color: AppTokens.textSecondary,
          ),
        ),
      ],
    );
  }

  String? _getAttachmentUrl(Map<String, dynamic> attachment) {
    final downloadUrl = attachment['downloadUrl'] as String?;
    if (downloadUrl != null && downloadUrl.trim().isNotEmpty) {
      return downloadUrl;
    }
    final blobUri = attachment['blobStorageUri'] as String?;
    if (blobUri != null && blobUri.trim().isNotEmpty) {
      return blobUri;
    }
    final filePath =
        attachment['filePath'] as String? ?? attachment['url'] as String?;
    if (filePath != null && filePath.trim().isNotEmpty) {
      return filePath;
    }
    return null;
  }

  Widget _buildPreview(Map<String, dynamic> attachment) {
    final bool isVideo = attachment['fileType'] == 'video';
    final primaryRawUrl = _getAttachmentUrl(attachment);

    if (primaryRawUrl == null) {
      return Center(
        child: Text(
          _t('رابط المرفق غير متاح', 'Attachment URL unavailable.'),
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      );
    }

    final primaryUrl = _resolveUrl(primaryRawUrl);

    if (isVideo) {
      return _InlineVideoPlayer(key: ValueKey(primaryUrl), url: primaryUrl);
    }

    final fallbackRawUrl = attachment['blobStorageUri'] as String?;
    final fallbackUrl = (fallbackRawUrl != null && fallbackRawUrl.isNotEmpty)
        ? _resolveUrl(fallbackRawUrl)
        : null;

    return SmartNetworkImage(
      url: primaryUrl,
      fit: BoxFit.contain,
      width: double.infinity,
      headers: const {'Accept': 'image/*'},
      loadingBuilder: (context) => const Center(
        child: CircularProgressIndicator(color: AppTokens.turquoise500),
      ),
      errorBuilder: (context, error, stackTrace) {
        debugPrint(
            'Failed to load image from primaryUrl: $primaryUrl. Error: $error');

        if (fallbackUrl != null && fallbackUrl != primaryUrl) {
          return SmartNetworkImage(
            url: fallbackUrl,
            fit: BoxFit.contain,
            width: double.infinity,
            headers: const {'Accept': 'image/*'},
            loadingBuilder: (ctx) => const Center(
              child: CircularProgressIndicator(color: AppTokens.turquoise500),
            ),
            errorBuilder: (ctx, err, stack) =>
                _buildImageErrorWidget(error.toString()),
          );
        }

        return _buildImageErrorWidget(error.toString());
      },
    );
  }

  Widget _buildImageErrorWidget(String errorDetails) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.s16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.broken_image_outlined,
              color: Colors.white70, size: 40),
          const SizedBox(height: AppTokens.s8),
          Text(
            _t('تعذر تحميل الصورة', 'Failed to load image.'),
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            errorDetails,
            style: const TextStyle(color: Colors.white38, fontSize: 10),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _InlineVideoPlayer extends StatefulWidget {
  final String url;
  const _InlineVideoPlayer({super.key, required this.url});

  @override
  State<_InlineVideoPlayer> createState() => _InlineVideoPlayerState();
}

class _InlineVideoPlayerState extends State<_InlineVideoPlayer> {
  late VideoPlayerController _controller;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        if (mounted) setState(() {});
      }).catchError((error) {
        if (mounted) {
          setState(() {
            _hasError = true;
          });
        }
        debugPrint('Video Player Error: $error');
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return const Center(
        child: Text(
          'Failed to load video.',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
      );
    }

    if (!_controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: AppTokens.turquoise500),
      );
    }

    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          VideoPlayer(_controller),
          VideoProgressIndicator(
            _controller,
            allowScrubbing: true,
            colors: const VideoProgressColors(
              playedColor: AppTokens.turquoise500,
              bufferedColor: Colors.white30,
              backgroundColor: Colors.white12,
            ),
          ),
          IconButton(
            icon: Icon(
              _controller.value.isPlaying
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_fill,
              color: Colors.white,
              size: 44,
            ),
            onPressed: () => setState(() => _controller.value.isPlaying
                ? _controller.pause()
                : _controller.play()),
          ),
        ],
      ),
    );
  }
}
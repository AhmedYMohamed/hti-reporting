import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../core/constants/report_options.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/hti_chip.dart';
import '../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/report_service.dart';
import '../widgets/language_switcher_button.dart';
import '../widgets/report_chat_widget.dart';
import '../widgets/smart_network_image/smart_network_image.dart';

class CitizenReportDetailsScreen extends StatefulWidget {
  final String reportId;
  final ReportModel? initialReport;

  const CitizenReportDetailsScreen({
    super.key,
    required this.reportId,
    this.initialReport,
  });

  @override
  State<CitizenReportDetailsScreen> createState() =>
      _CitizenReportDetailsScreenState();
}

class _CitizenReportDetailsScreenState extends State<CitizenReportDetailsScreen> {
  late Future<ReportModel> _reportFuture;
  late Future<List<StatusHistoryModel>> _historyFuture;
  int _selectedAttachmentIndex = 0;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String ar, String en) => _isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _loadReport();
    _loadHistory();
  }

  void _loadReport() {
    final auth = context.read<AuthProvider>();
    if (auth.token != null) {
      _reportFuture =
          ReportService().getReportById(auth.token!, widget.reportId);
    } else if (widget.initialReport != null) {
      _reportFuture = Future.value(widget.initialReport!);
    } else {
      _reportFuture = Future.error('User not authenticated');
    }
  }

  void _loadHistory() {
    final auth = context.read<AuthProvider>();
    if (auth.token != null) {
      _historyFuture = ReportService().getHistory(auth.token!, widget.reportId);
    } else {
      _historyFuture = Future.value(const <StatusHistoryModel>[]);
    }
  }

  void _refreshAll() {
    setState(() {
      _loadReport();
      _loadHistory();
    });
  }

  bool _isVideoAttachment(AttachmentModel attachment) {
    final type = attachment.fileType.toLowerCase();
    if (type == 'video') return true;
    final url = attachment.displayUrl.toLowerCase();
    return url.contains('.mp4') ||
        url.contains('.mov') ||
        url.contains('.avi') ||
        url.contains('.webm') ||
        url.contains('.mkv');
  }

  String _statusLabel(String status) {
    if (_isArabic) return ReportOptions.statusAr[status] ?? status;
    switch (status) {
      case 'Submitted':
        return 'Submitted';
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

  String _categoryLabel(String? categoryId) {
    if (categoryId == null || categoryId.isEmpty) return '';
    if (_isArabic) return ReportOptions.categoryAr[categoryId] ?? categoryId;
    return AppLocalizations.of(context)?.translate('cat_$categoryId') ??
        categoryId;
  }

  String _fmt(DateTime date) {
    final local = date.toLocal();
    final hour24 = local.hour;
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final suffix = hour24 < 12 ? _t('ص', 'AM') : _t('م', 'PM');
    return '${local.day}/${local.month} · $hour12:$minute $suffix';
  }

  void _openImageLightbox(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black.withValues(alpha: 0.95),
        insetPadding: const EdgeInsets.all(AppTokens.s12),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              panEnabled: true,
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4.0,
              child: SmartNetworkImage(
                url: imageUrl,
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (c, err, stack) => const Center(
                  child: Icon(Icons.broken_image_outlined,
                      color: Colors.white70, size: 64),
                ),
              ),
            ),
            Positioned(
              top: AppTokens.s16,
              right: AppTokens.s16,
              child: Pressable(
                onTap: () => Navigator.of(ctx).pop(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(loc),
            Expanded(
              child: FutureBuilder<ReportModel>(
                future: _reportFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppTokens.blue600),
                    );
                  }
                  if (snapshot.hasError && !snapshot.hasData) {
                    return _buildError(snapshot.error, loc);
                  }

                  final report = snapshot.data ?? widget.initialReport!;
                  return RefreshIndicator(
                    color: AppTokens.blue600,
                    onRefresh: () async => _refreshAll(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppTokens.s20,
                        AppTokens.s4,
                        AppTokens.s20,
                        AppTokens.s32,
                      ),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        _buildSummaryCard(report),
                        if (report.status == 'ReturnedToReporter' ||
                            report.status == 'Rejected') ...[
                          const SizedBox(height: AppTokens.s12),
                          _buildEditActionCard(report, loc),
                        ],
                        const SizedBox(height: AppTokens.s12),
                        _buildNotesCard(report, loc),
                        const SizedBox(height: AppTokens.s20),
                        _buildSectionTitle(
                            loc?.translate('description') ??
                                _t('الوصف', 'Description')),
                        const SizedBox(height: AppTokens.s8),
                        _buildDescriptionCard(report),
                        const SizedBox(height: AppTokens.s20),
                        _buildSectionTitle(
                            _t('تتبع الحالة', 'Status timeline')),
                        const SizedBox(height: AppTokens.s12),
                        _buildTimeline(report),
                        if (report.attachments.isNotEmpty) ...[
                          const SizedBox(height: AppTokens.s20),
                          _buildSectionTitle(
                              loc?.translate('evidence') ??
                                  _t('المرفقات', 'Evidence')),
                          const SizedBox(height: AppTokens.s12),
                          _buildEvidenceSection(report, loc),
                        ],
                        if (!report.isClosed) ...[
                          const SizedBox(height: AppTokens.s20),
                          _buildSectionTitle(
                              _t('التواصل مع فريق الأمن',
                                  'Chat with the security team')),
                          const SizedBox(height: AppTokens.s12),
                          SizedBox(
                            height: 350,
                            child: ReportChatWidget(
                              reportId: report.reportId,
                              token: context.read<AuthProvider>().token!,
                              currentUserId:
                                  context.read<AuthProvider>().userId!,
                            ),
                          ),
                        ],
                      ],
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
                  _t('تفاصيل وتتبع البلاغ', 'Details and tracking'),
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
          const SizedBox(width: AppTokens.s4),
          Pressable(
            onTap: _refreshAll,
            child: Container(
              width: AppTokens.iconBox,
              height: AppTokens.iconBox,
              decoration: BoxDecoration(
                color: AppTokens.surface,
                borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                border: Border.all(color: AppTokens.line),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.refresh_rounded,
                  size: 20, color: AppTokens.blue600),
            ),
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

  Widget _buildSummaryCard(ReportModel report) {
    final color = statusFg(report.status);
    final category = _categoryLabel(report.categoryId);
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
            children: [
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
                  '#${report.reportId}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.blue600,
                  ),
                ),
              ),
              const Spacer(),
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
                  _statusLabel(report.status),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s12),
          Text(
            report.title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTokens.text,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTokens.s8),
          Wrap(
            spacing: AppTokens.s8,
            runSpacing: AppTokens.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (category.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.s8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTokens.bg,
                    borderRadius: BorderRadius.circular(AppTokens.radiusChip),
                    border: Border.all(color: AppTokens.line),
                  ),
                  child: Text(
                    category,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.textSecondary,
                    ),
                  ),
                ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time_rounded,
                      size: 13, color: AppTokens.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    _fmt(report.createdAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTokens.textSecondary,
                    ),
                  ),
                ],
              ),
              if (report.isOverdue)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.s8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTokens.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppTokens.radiusChip),
                  ),
                  child: Text(
                    _t('متأخر', 'Overdue'),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.warning,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard(ReportModel report, AppLocalizations? loc) {
    final hasNote =
        report.officerNote != null && report.officerNote!.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(AppTokens.s16),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(
          color: hasNote
              ? AppTokens.blue600.withValues(alpha: 0.35)
              : AppTokens.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppTokens.iconBox,
                height: AppTokens.iconBox,
                decoration: BoxDecoration(
                  color: AppTokens.iconBoxBg,
                  borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.shield_outlined,
                    size: 20, color: AppTokens.blue600),
              ),
              const SizedBox(width: AppTokens.s12),
              Expanded(
                child: Text(
                  loc?.translate('officerNotes') ??
                      _t('ملاحظات فريق الأمن', 'Security team notes'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s12),
          if (hasNote)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppTokens.s12),
              decoration: BoxDecoration(
                color: AppTokens.bg,
                borderRadius: BorderRadius.circular(AppTokens.radiusField),
              ),
              child: SelectableText(
                report.officerNote!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTokens.text,
                  height: 1.8,
                ),
              ),
            )
          else
            Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 16, color: AppTokens.textSecondary),
                const SizedBox(width: AppTokens.s8),
                Expanded(
                  child: Text(
                    loc?.translate('noOfficerNotesYet') ??
                        _t('فريق الأمن لسه مضافش ملاحظات.',
                            'No notes from the team yet.'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTokens.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(ReportModel report) {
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
          SelectableText(
            report.descriptionText,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppTokens.text,
              height: 1.9,
            ),
          ),
          if ((report.location ?? '').isNotEmpty) ...[
            const SizedBox(height: AppTokens.s12),
            Row(
              children: [
                const Icon(Icons.place_outlined,
                    size: 14, color: AppTokens.blue600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    report.location!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTokens.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if ((report.buildingName ?? '').isNotEmpty) ...[
            const SizedBox(height: AppTokens.s8),
            Row(
              children: [
                const Icon(Icons.apartment_outlined,
                    size: 14, color: AppTokens.textSecondary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    report.buildingName!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTokens.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeline(ReportModel report) {
    return FutureBuilder<List<StatusHistoryModel>>(
      future: _historyFuture,
      builder: (context, snapshot) {
        final history = snapshot.data ?? const <StatusHistoryModel>[];
        if (history.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(AppTokens.s16),
            decoration: BoxDecoration(
              color: AppTokens.surface,
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              border: Border.all(color: AppTokens.line),
            ),
            child: Row(
              children: [
                _PulsingDot(color: statusFg(report.status)),
                const SizedBox(width: AppTokens.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _statusLabel(report.status),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTokens.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _fmt(report.updatedAt ?? report.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.s16,
            AppTokens.s16,
            AppTokens.s16,
            AppTokens.s8,
          ),
          decoration: BoxDecoration(
            color: AppTokens.surface,
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            border: Border.all(color: AppTokens.line),
          ),
          child: Column(
            children: [
              for (var i = 0; i < history.length; i++)
                _buildTimelineStep(
                  entry: history[i],
                  isLast: i == history.length - 1,
                  isCurrent: i == history.length - 1,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineStep({
    required StatusHistoryModel entry,
    required bool isLast,
    required bool isCurrent,
  }) {
    final color = statusFg(entry.toStatus);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                if (isCurrent)
                  _PulsingDot(color: color)
                else
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(top: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTokens.turquoise500,
                    ),
                  ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: AppTokens.line,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.s12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? AppTokens.s8 : AppTokens.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _statusLabel(entry.toStatus),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isCurrent ? FontWeight.w700 : FontWeight.w600,
                            color: isCurrent ? AppTokens.text : AppTokens.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        _fmt(entry.createdAt),
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppTokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if ((entry.note ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      entry.note!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTokens.textSecondary,
                        height: 1.7,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceSection(ReportModel report, AppLocalizations? loc) {
    final safeIndex =
        _selectedAttachmentIndex < report.attachments.length
            ? _selectedAttachmentIndex
            : 0;
    final currentAttachment = report.attachments[safeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          child: Container(
            color: AppTokens.navy900,
            constraints: const BoxConstraints(minHeight: 220, maxHeight: 340),
            width: double.infinity,
            child: _buildAttachmentPreview(currentAttachment),
          ),
        ),
        if (report.attachments.length > 1) ...[
          const SizedBox(height: AppTokens.s12),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: report.attachments.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppTokens.s8),
              itemBuilder: (context, index) {
                final att = report.attachments[index];
                final isSelected = index == safeIndex;
                final isVideo = _isVideoAttachment(att);
                return Pressable(
                  onTap: () => setState(() => _selectedAttachmentIndex = index),
                  child: Container(
                    width: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                      border: Border.all(
                        color: isSelected ? AppTokens.blue600 : AppTokens.line,
                        width: isSelected ? 2 : 1.2,
                      ),
                      color: AppTokens.surface,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: isVideo
                        ? const Center(
                            child: Icon(Icons.play_circle_outline_rounded,
                                size: 22, color: AppTokens.blue600),
                          )
                        : SmartNetworkImage(
                            url: att.displayUrl,
                            fit: BoxFit.cover,
                            width: 64,
                            height: 64,
                            errorBuilder: (ctx, err, stack) => const Center(
                              child: Icon(Icons.broken_image_outlined,
                                  size: 20, color: AppTokens.textSecondary),
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: AppTokens.s8),
        Text(
          '${safeIndex + 1} ${loc?.translate('of') ?? _t('من', 'of')} ${report.attachments.length}',
          style: const TextStyle(
            fontSize: 11,
            color: AppTokens.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentPreview(AttachmentModel attachment) {
    final url = attachment.displayUrl;
    final isVideo = _isVideoAttachment(attachment);

    if (isVideo) {
      return _InlineVideoPlayer(key: ValueKey(url), url: url);
    }

    return GestureDetector(
      onTap: () => _openImageLightbox(context, url),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          SmartNetworkImage(
            url: url,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            headers: const {'Accept': 'image/*'},
            loadingBuilder: (context) => const Center(
              child: CircularProgressIndicator(color: AppTokens.turquoise500),
            ),
            errorBuilder: (context, error, stackTrace) => Container(
              padding: const EdgeInsets.all(AppTokens.s16),
              color: AppTokens.navy900,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.broken_image_outlined,
                      color: Colors.white54, size: 40),
                  const SizedBox(height: AppTokens.s8),
                  Text(
                    error.toString(),
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: AppTokens.s12,
            right: AppTokens.s12,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.s12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: AppTokens.navy900.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(AppTokens.radiusChip),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.zoom_in_rounded, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'تكبير',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  Widget _buildEditActionCard(ReportModel report, AppLocalizations? loc) {
    final isReturnedByLawyer = report.status == 'ReturnedToReporter';
    final accent =
        isReturnedByLawyer ? AppTokens.warning : AppTokens.statusRejectedFg;

    final titleText = isReturnedByLawyer
        ? (loc?.translate('returnedByLawyerTitle') ??
            _t('مطلوب تعديلات على البلاغ', 'Changes requested'))
        : (loc?.translate('rejectedByOfficerTitle') ??
            _t('تم رفض البلاغ ومطلوب تعديل', 'Report rejected, edit needed'));

    final feedbackText = report.securityNote ??
        _t('طلبت إدارة المعهد تعديل أو استكمال بيانات البلاغ.',
            'The institute asked you to edit or complete the report.');

    return Container(
      padding: const EdgeInsets.all(AppTokens.s16),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isReturnedByLawyer
                    ? Icons.edit_note_rounded
                    : Icons.report_gmailerrorred_rounded,
                color: accent,
                size: 22,
              ),
              const SizedBox(width: AppTokens.s8),
              Expanded(
                child: Text(
                  titleText,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s8),
          Text(
            feedbackText,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTokens.text,
              height: 1.8,
            ),
          ),
          const SizedBox(height: AppTokens.s12),
          Pressable(
            onTap: () => _showEditReportDialog(report),
            child: Container(
              height: AppTokens.buttonHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppTokens.primaryGradient,
                borderRadius: BorderRadius.circular(AppTokens.radiusButton),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.edit_rounded, size: 16, color: Colors.white),
                  const SizedBox(width: AppTokens.s8),
                  Text(
                    loc?.translate('editReportButton') ??
                        _t('تعديل البلاغ وإعادة الإرسال', 'Edit and resubmit'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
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

  Widget _buildError(Object? error, AppLocalizations? loc) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.s24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTokens.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.error_outline_rounded,
                  size: 26, color: AppTokens.danger),
            ),
            const SizedBox(height: AppTokens.s16),
            Text(
              '${loc?.translate('failedToLoadReport') ?? _t('تعذر تحميل البلاغ', 'Failed to load report')}: $error',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTokens.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: AppTokens.s16),
            Pressable(
              onTap: _refreshAll,
              child: Container(
                height: AppTokens.buttonHeight,
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTokens.surface,
                  borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                  border: Border.all(color: AppTokens.line),
                ),
                child: Text(
                  loc?.translate('refresh') ?? _t('تحديث', 'Refresh'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.blue600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditReportDialog(ReportModel report) {
    final titleController = TextEditingController(text: report.title);
    final descriptionController =
        TextEditingController(text: report.descriptionText);
    final locationController = TextEditingController(text: report.location ?? '');
    String selectedCategory = (report.categoryId ?? '').isNotEmpty
        ? report.categoryId!
        : ReportOptions.categories.first;
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            ),
            title: Row(
              children: [
                const Icon(Icons.edit_rounded,
                    color: AppTokens.blue600, size: 20),
                const SizedBox(width: AppTokens.s8),
                Text(
                  _t('تعديل البلاغ', 'Edit report'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppTokens.text,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _dialogLabel(_t('عنوان البلاغ', 'Report title')),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleController,
                    style: const TextStyle(fontSize: 13),
                    decoration: _dialogDecor(),
                  ),
                  const SizedBox(height: AppTokens.s12),
                  _dialogLabel(_t('الفئة', 'Category')),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    style: const TextStyle(fontSize: 13, color: AppTokens.text),
                    decoration: _dialogDecor(),
                    items: ReportOptions.categories
                        .map((c) => DropdownMenuItem<String>(
                              value: c,
                              child: Text(_categoryLabel(c)),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: AppTokens.s12),
                  _dialogLabel(_t('الموقع', 'Location')),
                  const SizedBox(height: 6),
                  TextField(
                    controller: locationController,
                    style: const TextStyle(fontSize: 13),
                    decoration: _dialogDecor(),
                  ),
                  const SizedBox(height: AppTokens.s12),
                  _dialogLabel(_t('تفاصيل البلاغ', 'Report details')),
                  const SizedBox(height: 6),
                  TextField(
                    controller: descriptionController,
                    maxLines: 4,
                    style: const TextStyle(fontSize: 13, height: 1.7),
                    decoration: _dialogDecor(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                child: Text(
                  _t('إلغاء', 'Cancel'),
                  style: const TextStyle(color: AppTokens.textSecondary),
                ),
              ),
              Pressable(
                onTap: isSubmitting
                    ? null
                    : () async {
                        final auth = context.read<AuthProvider>();
                        final token = auth.token;
                        if (token == null) return;
                        setDialogState(() => isSubmitting = true);
                        try {
                          await ReportService().updateReport(
                            reportId: report.reportId,
                            token: token,
                            title: titleController.text.trim(),
                            description: descriptionController.text.trim(),
                            location: locationController.text.trim(),
                            categoryId: selectedCategory,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(_t(
                                    'تم تعديل البلاغ وإعادة إرساله',
                                    'Report updated and resubmitted')),
                                backgroundColor: AppTokens.success,
                              ),
                            );
                            _refreshAll();
                          }
                        } catch (e) {
                          setDialogState(() => isSubmitting = false);
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(
                                    '${_t('فشل التعديل', 'Update failed')}: $e'),
                                backgroundColor: AppTokens.danger,
                              ),
                            );
                          }
                        }
                      },
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.s20),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: AppTokens.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          _t('حفظ وإرسال', 'Save and send'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _dialogLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 12.5,
        color: AppTokens.text,
      ),
    );
  }

  InputDecoration _dialogDecor() {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppTokens.s12,
        vertical: AppTokens.s12,
      ),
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
    );
  }
}

/// نقطة تنبض للخطوة الحالية في التايم لاين.
class _PulsingDot extends StatefulWidget {
  final Color color;

  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          width: 12 + (t * 6),
          height: 12 + (t * 6),
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: 0.25),
            border: Border.all(color: widget.color, width: 2),
          ),
        );
      },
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_off_rounded, color: Colors.white54, size: 40),
            SizedBox(height: 8),
            Text(
              'تعذر تشغيل الفيديو',
              style: TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
          ],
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
          Center(
            child: IconButton(
              icon: Icon(
                _controller.value.isPlaying
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_fill,
                color: Colors.white,
                size: 52,
              ),
              onPressed: () => setState(() => _controller.value.isPlaying
                  ? _controller.pause()
                  : _controller.play()),
            ),
          ),
        ],
      ),
    );
  }
}
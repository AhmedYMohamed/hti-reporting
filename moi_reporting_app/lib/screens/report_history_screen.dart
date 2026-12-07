import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/report_options.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/hti_chip.dart';
import '../core/widgets/pressable.dart';
import '../core/widgets/report_card.dart';
import '../core/widgets/skeleton.dart';
import '../core/widgets/stagger_list.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/report_service.dart';
import '../widgets/language_switcher_button.dart';
import 'citizen_report_details_screen.dart';

class ReportHistoryScreen extends StatefulWidget {
  const ReportHistoryScreen({super.key});

  @override
  State<ReportHistoryScreen> createState() => _ReportHistoryScreenState();
}

class _ReportHistoryScreenState extends State<ReportHistoryScreen> {
  late Future<List<ReportModel>> _reportsFuture;
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  String _filter = 'all';

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String ar, String en) => _isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadReports({bool forceRefresh = false}) {
    final auth = context.read<AuthProvider>();
    final token = auth.token;
    if (token == null) {
      _reportsFuture = Future<List<ReportModel>>.value(const []);
      return;
    }
    _reportsFuture =
        ReportService().getMyReports(token, forceRefresh: forceRefresh);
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

  String _dateLabel(DateTime date) {
    const arMonths = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    const enMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = date.toLocal();
    if (_isArabic) {
      return '${local.day} ${arMonths[local.month - 1]}';
    }
    return '${local.day} ${enMonths[local.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchField(),
            const SizedBox(height: AppTokens.s12),
            _buildFilters(),
            const SizedBox(height: AppTokens.s12),
            Expanded(
              child: FutureBuilder<List<ReportModel>>(
                future: _reportsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoading();
                  }
                  if (snapshot.hasError) {
                    return _buildError(snapshot.error);
                  }
                  final all = snapshot.data ?? const <ReportModel>[];
                  final filtered = _applyFilters(all);
                  if (all.isEmpty) {
                    return _buildEmpty();
                  }
                  if (filtered.isEmpty) {
                    return _buildNoMatches();
                  }
                  return RefreshIndicator(
                    color: AppTokens.blue600,
                    onRefresh: () async {
                      setState(() => _loadReports(forceRefresh: true));
                      try {
                        await _reportsFuture;
                      } catch (_) {}
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppTokens.s20,
                        AppTokens.s4,
                        AppTokens.s20,
                        AppTokens.s32,
                      ),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        StaggerList(
                          children: [
                            for (final report in filtered)
                              Padding(
                                padding: const EdgeInsets.only(
                                    bottom: AppTokens.s12),
                                child: _buildReportCard(report),
                              ),
                          ],
                        ),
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

  List<ReportModel> _applyFilters(List<ReportModel> reports) {
    final query = _query.trim().toLowerCase();
    return reports.where((r) {
      final matchesFilter = _filter == 'all' || r.status == _filter;
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return r.title.toLowerCase().contains(query) ||
          r.descriptionText.toLowerCase().contains(query) ||
          r.reportId.toLowerCase().contains(query);
    }).toList();
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s16,
        AppTokens.s12,
        AppTokens.s8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('سجل البلاغات', 'Report history'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _t('كل بلاغاتك وحالتها', 'All your reports and their status'),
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
            onTap: () => setState(() => _loadReports(forceRefresh: true)),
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

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s20),
      child: Container(
        height: AppTokens.fieldHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s12),
        decoration: BoxDecoration(
          color: AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusField),
          border: Border.all(color: AppTokens.line, width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded,
                size: 20, color: AppTokens.textSecondary),
            const SizedBox(width: AppTokens.s8),
            Expanded(
              child: TextField(
                controller: _searchController,
                style: const TextStyle(fontSize: 13.5),
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText: _t('ابحث برقم البلاغ أو العنوان',
                      'Search by report number or title'),
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.textSecondary,
                  ),
                ),
              ),
            ),
            if (_query.isNotEmpty)
              Pressable(
                onTap: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
                child: const Icon(Icons.close_rounded,
                    size: 18, color: AppTokens.textSecondary),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final filters = <String, String>{
      'all': _t('الكل', 'All'),
      'InProgress': _t('قيد التنفيذ', 'In progress'),
      'Resolved': _t('تم الحل', 'Resolved'),
      'Rejected': _t('مرفوض', 'Rejected'),
    };
    return SizedBox(
      height: AppTokens.chipHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s20),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppTokens.s8),
        itemBuilder: (context, index) {
          final entry = filters.entries.elementAt(index);
          return HtiChip(
            label: entry.value,
            selected: _filter == entry.key,
            onTap: () => setState(() => _filter = entry.key),
          );
        },
      ),
    );
  }

  Widget _buildReportCard(ReportModel report) {
    return ReportCard(
      title: report.title,
      subtitle: '#${report.reportId} · ${_dateLabel(report.createdAt)}',
      status: report.status,
      statusLabel: _statusLabel(report.status),
      icon: Icon(
        Icons.report_problem_rounded,
        size: 20,
        color: statusFg(report.status),
      ),
      showStatusBar: true,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CitizenReportDetailsScreen(
              reportId: report.reportId,
              initialReport: report,
            ),
          ),
        ).then((_) {
          if (mounted) setState(() => _loadReports());
        });
      },
    );
  }

  Widget _buildLoading() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s4,
        AppTokens.s20,
        AppTokens.s20,
      ),
      children: const [
        SkeletonBox(height: 92, radius: AppTokens.radiusCard),
        SizedBox(height: AppTokens.s12),
        SkeletonBox(height: 92, radius: AppTokens.radiusCard),
        SizedBox(height: AppTokens.s12),
        SkeletonBox(height: 92, radius: AppTokens.radiusCard),
      ],
    );
  }

  Widget _buildError(Object? error) {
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
              '${AppLocalizations.of(context)?.translate('errorLoadingReports') ?? _t('تعذر تحميل البلاغات', 'Could not load reports')}: $error',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTokens.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: AppTokens.s16),
            Pressable(
              onTap: () => setState(() => _loadReports(forceRefresh: true)),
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
                  _t('حاول تاني', 'Try again'),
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

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.s24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTokens.iconBoxBg,
                borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.receipt_long_outlined,
                  size: 28, color: AppTokens.blue600),
            ),
            const SizedBox(height: AppTokens.s16),
            Text(
              AppLocalizations.of(context)?.translate('noReportsFound') ??
                  _t('مفيش بلاغات لسه', 'No reports yet'),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTokens.text,
              ),
            ),
            const SizedBox(height: AppTokens.s4),
            Text(
              _t('أول ما تبعت بلاغ هيظهر هنا',
                  'Your first report will appear here'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppTokens.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoMatches() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.s24),
        child: Text(
          _t('مفيش نتائج مطابقة للبحث', 'No reports match your search'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: AppTokens.textSecondary,
          ),
        ),
      ),
    );
  }
}
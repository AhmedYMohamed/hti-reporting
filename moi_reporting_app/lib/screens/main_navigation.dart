import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/report_options.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/hti_bottom_nav.dart';
import '../core/widgets/orbit_hero.dart';
import '../core/widgets/pressable.dart';
import '../core/widgets/report_card.dart';
import '../core/widgets/skeleton.dart';
import '../core/widgets/stagger_list.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/report_service.dart';
import '../widgets/language_switcher_button.dart';
import 'assistant_screen.dart';
import 'notification_center_screen.dart';
import 'report_form.dart';
import 'report_history_screen.dart';

String _statusLabel(String status, bool isAr) {
  if (isAr) return ReportOptions.statusAr[status] ?? status;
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

String _relativeTime(DateTime when, bool isAr) {
  final diff = DateTime.now().difference(when);
  if (diff.inMinutes < 1) return isAr ? 'الآن' : 'now';
  if (diff.inMinutes < 60) {
    return isAr ? 'منذ ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
  }
  if (diff.inHours < 24) {
    final h = diff.inHours;
    if (!isAr) return '${h}h ago';
    if (h == 1) return 'منذ ساعة';
    if (h == 2) return 'منذ ساعتين';
    return 'منذ $h ساعات';
  }
  if (diff.inDays == 1) return isAr ? 'أمس' : 'yesterday';
  if (diff.inDays < 30) {
    return isAr ? 'منذ ${diff.inDays} يوم' : '${diff.inDays}d ago';
  }
  final months = (diff.inDays / 30).floor();
  return isAr ? 'منذ $months شهر' : '${months}mo ago';
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  void _select(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  void _openNewReport() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReportFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    String t(String ar, String en) => isAr ? ar : en;

    final pages = <Widget>[
      DashboardScreen(onTabSelected: _select),
      const ReportHistoryScreen(),
      const ChatbotScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: HtiBottomNav(
        currentIndex: _selectedIndex,
        onTap: _select,
        onFabTap: _openNewReport,
        fabIcon: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        items: [
          HtiNavItem(
            label: t('الرئيسية', 'Home'),
            icon: const Icon(Icons.home_outlined,
                size: 24, color: AppTokens.textSecondary),
            activeIcon:
                const Icon(Icons.home_rounded, size: 24, color: AppTokens.blue600),
          ),
          HtiNavItem(
            label: t('السجل', 'History'),
            icon: const Icon(Icons.receipt_long_outlined,
                size: 24, color: AppTokens.textSecondary),
            activeIcon: const Icon(Icons.receipt_long_rounded,
                size: 24, color: AppTokens.blue600),
          ),
          HtiNavItem(
            label: t('المساعد', 'Assistant'),
            icon: const Icon(Icons.chat_bubble_outline_rounded,
                size: 24, color: AppTokens.textSecondary),
            activeIcon: const Icon(Icons.chat_bubble_rounded,
                size: 24, color: AppTokens.blue600),
          ),
          HtiNavItem(
            label: t('الملف', 'Profile'),
            icon: const Icon(Icons.person_outline_rounded,
                size: 24, color: AppTokens.textSecondary),
            activeIcon: const Icon(Icons.person_rounded,
                size: 24, color: AppTokens.blue600),
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  final Function(int) onTabSelected;

  const DashboardScreen({super.key, required this.onTabSelected});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  int _totalCount = 0;
  int _resolvedCount = 0;
  int _activeCount = 0;
  List<ReportModel> _recent = const [];

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats({bool forceRefresh = false}) async {
    if (mounted) setState(() => _isLoading = true);
    try {
      final auth = context.read<AuthProvider>();
      final token = auth.token;
      if (token == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }
      final reports =
          await ReportService().getMyReports(token, forceRefresh: forceRefresh);
      final sorted = List<ReportModel>.from(reports)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (!mounted) return;
      setState(() {
        _totalCount = sorted.length;
        _resolvedCount = sorted.where((r) => r.status == 'Resolved').length;
        _activeCount = sorted.where((r) => !r.isClosed).length;
        _recent = sorted.take(3).toList();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _totalCount = 0;
        _resolvedCount = 0;
        _activeCount = 0;
        _recent = const [];
        _isLoading = false;
      });
    }
  }

  void _openNewReport() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReportFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    String t(String ar, String en) => isAr ? ar : en;

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: RefreshIndicator(
        color: AppTokens.blue600,
        onRefresh: () => _fetchStats(forceRefresh: true),
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _buildHeroSection(t),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildCta(t),
                  const SizedBox(height: AppTokens.s16),
                  _buildQuickActions(t),
                  const SizedBox(height: AppTokens.s24),
                  _buildActivityHeader(t),
                  const SizedBox(height: AppTokens.s12),
                  _buildActivityList(isAr, t),
                  const SizedBox(height: AppTokens.s32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(String Function(String, String) t) {
    return SizedBox(
      height: 356,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: OrbitHero(
              height: 300,
              moonAngle: 1.25,
              child: _buildHeroContent(t),
            ),
          ),
          Positioned(
            left: AppTokens.s20,
            right: AppTokens.s20,
            top: 256,
            child: _buildStatsCard(t),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroContent(String Function(String, String) t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s16,
        AppTokens.s20,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppTokens.avatar,
                height: AppTokens.avatar,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTokens.surface,
                  border: Border.all(color: AppTokens.turquoise500, width: 2),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.account_balance_rounded,
                    size: 20, color: AppTokens.navy900),
              ),
              const SizedBox(width: AppTokens.s8),
              Pressable(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NotificationCenterScreen()),
                ),
                child: Container(
                  width: AppTokens.avatar,
                  height: AppTokens.avatar,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.notifications_none_rounded,
                      size: 22, color: Colors.white),
                ),
              ),
              const Spacer(),
              Container(
                width: AppTokens.avatar,
                height: AppTokens.avatar,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTokens.turquoise500,
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.person_rounded,
                    size: 24, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s20),
          Text(
            t('أهلاً بيك', 'Welcome back'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTokens.s4),
          Text(
            t('بلّغ عن أي مشكلة في المعهد، وأمن الجامعة هيتابعها معاك',
                'Report any issue on campus and the security team will follow it up'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(String Function(String, String) t) {
    return Container(
      height: 92,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s8),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: AppTokens.floatingShadow,
      ),
      child: Row(
        children: [
          _buildStat(t('قيد المتابعة', 'Open'), _activeCount),
          _buildStat(t('تم الحل', 'Resolved'), _resolvedCount),
          _buildStat(t('إجمالي البلاغات', 'Total'), _totalCount),
        ],
      ),
    );
  }

  Widget _buildStat(String label, int value) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_isLoading)
            const SkeletonBox(width: 34, height: 22, radius: AppTokens.s8)
          else
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTokens.navy900,
                height: 1.3,
              ),
            ),
          const SizedBox(height: AppTokens.s4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCta(String Function(String, String) t) {
    return Pressable(
      onTap: _openNewReport,
      haptic: true,
      child: Container(
        height: AppTokens.ctaHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s20),
        decoration: BoxDecoration(
          gradient: AppTokens.primaryGradient,
          borderRadius: BorderRadius.circular(AppTokens.radiusCta),
          boxShadow: AppTokens.primaryBtnShadow,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('تقديم بلاغ جديد', 'File a new report'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t('بالصوت أو الصور مع تحديد موقعك',
                        'With voice, photos and your location'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppTokens.surface,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.mic_none_rounded,
                  size: 24, color: AppTokens.blue600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(String Function(String, String) t) {
    return Row(
      children: [
        _buildQuickAction(
          label: t('بلاغ صوتي', 'Voice report'),
          icon: Icons.mic_none_rounded,
          onTap: _openNewReport,
        ),
        const SizedBox(width: AppTokens.s12),
        _buildQuickAction(
          label: t('تتبع الحالة', 'Track status'),
          icon: Icons.schedule_rounded,
          onTap: () => widget.onTabSelected(1),
        ),
        const SizedBox(width: AppTokens.s12),
        _buildQuickAction(
          label: t('مساعد اللائحة', 'Handbook'),
          icon: Icons.menu_book_rounded,
          onTap: () => widget.onTabSelected(2),
        ),
      ],
    );
  }

  Widget _buildQuickAction({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.s16),
          decoration: BoxDecoration(
            color: AppTokens.surface,
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            border: Border.all(color: AppTokens.line),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTokens.iconBoxBg,
                  borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 20, color: AppTokens.blue600),
              ),
              const SizedBox(height: AppTokens.s8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppTokens.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivityHeader(String Function(String, String) t) {
    return Row(
      children: [
        Text(
          t('آخر النشاط', 'Recent activity'),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppTokens.text,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: () => widget.onTabSelected(1),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s8),
            minimumSize: const Size(0, AppTokens.touchMin - 12),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            t('الكل', 'See all'),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTokens.blue600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityList(bool isAr, String Function(String, String) t) {
    if (_isLoading) {
      return Column(
        children: const [
          SkeletonBox(height: 68, radius: AppTokens.radiusCard),
          SizedBox(height: AppTokens.s12),
          SkeletonBox(height: 68, radius: AppTokens.radiusCard),
        ],
      );
    }

    if (_recent.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppTokens.s20),
        decoration: BoxDecoration(
          color: AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(color: AppTokens.line),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTokens.iconBoxBg,
                borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.inbox_rounded,
                  size: 24, color: AppTokens.blue600),
            ),
            const SizedBox(height: AppTokens.s12),
            Text(
              t('مفيش بلاغات لسه', 'No reports yet'),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTokens.text,
              ),
            ),
            const SizedBox(height: AppTokens.s4),
            Text(
              t('أول بلاغ ليك هيظهر هنا مع حالته',
                  'Your first report will appear here with its status'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppTokens.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ),
      );
    }

    return StaggerList(
      children: [
        for (final report in _recent)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.s12),
            child: ReportCard(
              title: report.title,
              subtitle:
                  '${_relativeTime(report.createdAt, isAr)} · ${report.buildingName ?? report.buildingId}',
              status: report.status,
              statusLabel: _statusLabel(report.status, isAr),
              icon: Icon(
                Icons.report_problem_rounded,
                size: 20,
                color: statusFg(report.status),
              ),
              showStatusBar: true,
              onTap: () => widget.onTabSelected(1),
            ),
          ),
      ],
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final loc = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    String t(String ar, String en) => isAr ? ar : en;

    final isSecurity = auth.role == 'security' || auth.role == 'admin';

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppTokens.s32),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.s20,
              AppTokens.s32 + AppTokens.s12,
              AppTokens.s20,
              AppTokens.s24,
            ),
            decoration: const BoxDecoration(
              gradient: AppTokens.heroGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(AppTokens.radiusHero),
                bottomRight: Radius.circular(AppTokens.radiusHero),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.14),
                    border: Border.all(color: AppTokens.turquoise500, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.person_rounded,
                      size: 34, color: Colors.white),
                ),
                const SizedBox(height: AppTokens.s12),
                Text(
                  isSecurity ? t('حساب أمن', 'Security account') : t('حساب طالب', 'Student account'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if ((auth.team ?? '').isNotEmpty) ...[
                  const SizedBox(height: AppTokens.s4),
                  Text(
                    '${t('الفريق', 'Team')}: ${auth.team}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTokens.s20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s20),
            child: Column(
              children: [
                _ProfileTile(
                  icon: Icons.language_rounded,
                  title: loc?.translate('language') ?? t('اللغة', 'Language'),
                  trailing: const LanguageSwitcherButton(
                    backgroundColor: AppTokens.bg,
                    textColor: AppTokens.text,
                    iconColor: AppTokens.blue600,
                  ),
                ),
                _ProfileTile(
                  icon: Icons.settings_outlined,
                  title: loc?.translate('accountSettings') ??
                      t('إعدادات الحساب', 'Account settings'),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(loc?.translate('settingsSoon') ??
                          t('الإعدادات قريباً', 'Settings coming soon')),
                    ),
                  ),
                ),
                _ProfileTile(
                  icon: Icons.help_outline_rounded,
                  title: loc?.translate('helpSupport') ??
                      t('المساعدة والدعم', 'Help & support'),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(loc?.translate('helpSoon') ??
                          t('المساعدة قريباً', 'Help coming soon')),
                    ),
                  ),
                ),
                _ProfileTile(
                  icon: Icons.logout_rounded,
                  title: loc?.translate('logout') ?? t('تسجيل الخروج', 'Logout'),
                  danger: true,
                  onTap: () => auth.logout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  const _ProfileTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppTokens.danger : AppTokens.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.s12),
      child: Pressable(
        onTap: onTap,
        child: Container(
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
                  color: danger ? AppTokens.errorBg : AppTokens.iconBoxBg,
                  borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 20,
                  color: danger ? AppTokens.danger : AppTokens.blue600,
                ),
              ),
              const SizedBox(width: AppTokens.s12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                const Icon(Icons.chevron_left_rounded,
                    size: 20, color: AppTokens.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
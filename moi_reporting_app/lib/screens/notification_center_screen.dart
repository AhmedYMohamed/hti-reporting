import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_tokens.dart';
import '../core/widgets/pressable.dart';
import '../core/widgets/skeleton.dart';
import '../l10n/app_localizations.dart';
import '../models/notification_model.dart';
import '../providers/auth_provider.dart';
import '../services/notification_center_service.dart';
import '../services/report_service.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  final NotificationCenterService _service = NotificationCenterService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String ar, String en) => _isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchNotifications();
    });
  }

  Future<void> _fetchNotifications() async {
    final auth = context.read<AuthProvider>();
    final token = auth.token;
    final userId = auth.userId;
    if (token == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    if (mounted) setState(() => _isLoading = true);
    try {
      final list = await _service.getNotifications(token);

      // تحديث كاش البلاغات في الخلفية
      if (userId != null) {
        try {
          await ReportService().getMyReports(token, forceRefresh: true);
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _notifications = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _markAllRead() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    await _service.markAllAsRead(token);
    await _fetchNotifications();
  }

  Future<void> _markOneRead(NotificationModel item) async {
    if (item.isRead) return;
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    try {
      await _service.markAsRead(token, item.notificationId);
      await _fetchNotifications();
    } catch (_) {}
  }

  String _relativeTime(DateTime when) {
    final diff = DateTime.now().difference(when.toLocal());
    if (diff.inMinutes < 1) return _t('الآن', 'now');
    if (diff.inMinutes < 60) {
      return _isArabic ? 'منذ ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      if (!_isArabic) return '${h}h ago';
      if (h == 1) return 'منذ ساعة';
      if (h == 2) return 'منذ ساعتين';
      return 'منذ $h ساعات';
    }
    if (diff.inDays == 1) return _t('أمس', 'yesterday');
    if (diff.inDays < 30) {
      return _isArabic ? 'منذ ${diff.inDays} يوم' : '${diff.inDays}d ago';
    }
    final months = (diff.inDays / 30).floor();
    return _isArabic ? 'منذ $months شهر' : '${months}mo ago';
  }

  IconData _iconFor(String? type) {
    switch (type) {
      case 'status_change':
      case 'status':
        return Icons.swap_horiz_rounded;
      case 'comment':
        return Icons.chat_bubble_outline_rounded;
      case 'assignment':
        return Icons.person_add_alt_1_outlined;
      case 'resolved':
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(unread),
            Expanded(
              child: _isLoading
                  ? _buildLoading()
                  : _notifications.isEmpty
                      ? _buildEmpty()
                      : RefreshIndicator(
                          color: AppTokens.blue600,
                          onRefresh: _fetchNotifications,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppTokens.s20,
                              AppTokens.s4,
                              AppTokens.s20,
                              AppTokens.s32,
                            ),
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: _notifications.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppTokens.s12),
                            itemBuilder: (context, index) =>
                                _buildNotificationCard(_notifications[index]),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int unread) {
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
                  AppLocalizations.of(context)?.translate('notificationCenter') ??
                      _t('الإشعارات', 'Notifications'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unread > 0
                      ? _t('$unread غير مقروء', '$unread unread')
                      : _t('كل حاجة مقروءة', 'All caught up'),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Pressable(
            onTap: _notifications.isEmpty ? null : _markAllRead,
            child: Container(
              width: AppTokens.iconBox,
              height: AppTokens.iconBox,
              decoration: BoxDecoration(
                color: AppTokens.surface,
                borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                border: Border.all(color: AppTokens.line),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.done_all_rounded,
                size: 20,
                color: _notifications.isEmpty
                    ? AppTokens.textSecondary
                    : AppTokens.blue600,
              ),
            ),
          ),
          const SizedBox(width: AppTokens.s8),
          Pressable(
            onTap: _fetchNotifications,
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

  Widget _buildNotificationCard(NotificationModel item) {
    final isUnread = !item.isRead;
    return Pressable(
      onTap: () => _markOneRead(item),
      child: Container(
        padding: const EdgeInsets.all(AppTokens.s12),
        decoration: BoxDecoration(
          color: AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(
            color: isUnread
                ? AppTokens.blue600.withValues(alpha: 0.35)
                : AppTokens.line,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppTokens.iconBox,
              height: AppTokens.iconBox,
              decoration: BoxDecoration(
                color: isUnread ? AppTokens.iconBoxBg : AppTokens.bg,
                borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
              ),
              alignment: Alignment.center,
              child: Icon(
                _iconFor(item.type),
                size: 20,
                color: isUnread ? AppTokens.blue600 : AppTokens.textSecondary,
              ),
            ),
            const SizedBox(width: AppTokens.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight:
                                isUnread ? FontWeight.w700 : FontWeight.w600,
                            color: AppTokens.text,
                            height: 1.4,
                          ),
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(left: AppTokens.s8),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTokens.blue600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.s4),
                  Text(
                    item.body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTokens.textSecondary,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: AppTokens.s8),
                  Text(
                    _relativeTime(item.createdAt),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppTokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
        SkeletonBox(height: 88, radius: AppTokens.radiusCard),
        SizedBox(height: AppTokens.s12),
        SkeletonBox(height: 88, radius: AppTokens.radiusCard),
        SizedBox(height: AppTokens.s12),
        SkeletonBox(height: 88, radius: AppTokens.radiusCard),
      ],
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
              child: const Icon(Icons.notifications_none_rounded,
                  size: 28, color: AppTokens.blue600),
            ),
            const SizedBox(height: AppTokens.s16),
            Text(
              AppLocalizations.of(context)?.translate('noNotifications') ??
                  _t('مفيش إشعارات لسه', 'No notifications yet'),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTokens.text,
              ),
            ),
            const SizedBox(height: AppTokens.s4),
            Text(
              _t('هتلاقي هنا أي تحديث على بلاغاتك',
                  'Updates on your reports will show up here'),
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
}
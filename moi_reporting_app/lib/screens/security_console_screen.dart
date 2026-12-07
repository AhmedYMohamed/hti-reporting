import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../core/constants/report_options.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/hti_chip.dart';
import '../core/widgets/orbit_hero.dart';
import '../core/widgets/pressable.dart';
import '../core/widgets/skeleton.dart';
import '../core/widgets/stagger_list.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../services/location_service.dart';
import '../services/security_service.dart';
import '../widgets/language_switcher_button.dart';
import 'notification_center_screen.dart';
import 'security_map_screen.dart';
import 'security_report_details_screen.dart';

class OfficerDashboardScreen extends StatefulWidget {
  const OfficerDashboardScreen({super.key});

  @override
  State<OfficerDashboardScreen> createState() => _OfficerDashboardScreenState();
}

class _OfficerDashboardScreenState extends State<OfficerDashboardScreen> {
  final OfficerService _officerService = OfficerService();

  bool _isLoading = false;
  Map<String, int> _stats = {
    'Submitted': 0,
    'InProgress': 0,
    'Resolved': 0,
  };

  List<Map<String, dynamic>> _nearbyReports = [];
  double? _currentLat;
  double? _currentLon;
  String _locationStatus = '';

  /// latest | urgent | nearest
  String _sort = 'latest';

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String ar, String en) => _isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchLocationAndData();
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      final Position position = await LocationService.getCurrentLocation();
      _currentLat = position.latitude;
      _currentLon = position.longitude;

      var addressName =
          '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';

      final fetchedName = await _officerService.getLocationName(
          position.latitude, position.longitude);
      if (fetchedName != null && fetchedName.isNotEmpty) {
        addressName = fetchedName;
      }

      if (mounted) {
        setState(() => _locationStatus = addressName);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _locationStatus =
            AppLocalizations.of(context)?.translate('errorFetchingLocation') ??
                _t('الموقع غير متاح', 'Location unavailable'));
      }
    }
  }

  List<Map<String, dynamic>> _parseReports(List<dynamic> reportsData) {
    return reportsData.map((e) {
      DateTime? createdAt;
      if (e['createdAt'] != null) {
        createdAt = DateTime.tryParse(e['createdAt'].toString())?.toLocal();
      }
      return <String, dynamic>{
        'id': e['reportId'].toString(),
        'title': e['title'] ?? 'No Title',
        'location': e['location'] ?? 'Unknown Location',
        'status': e['status'] ?? 'Submitted',
        'latitude': e['latitude'],
        'longitude': e['longitude'],
        'createdAt': createdAt,
        'date': createdAt != null
            ? createdAt.toString().split(' ')[0]
            : 'N/A',
      };
    }).toList();
  }

  Future<void> _fetchLocationAndData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _locationStatus =
          AppLocalizations.of(context)?.translate('fetchingLocation') ??
              _t('بنجيب موقعك…', 'Fetching location…');
    });

    try {
      await _getCurrentLocation();
      final results = await Future.wait([
        _officerService.getDashboardStats(),
        _officerService.getNearbyReports(
          latitude: _currentLat,
          longitude: _currentLon,
        ),
      ]);

      if (mounted) {
        setState(() {
          _stats = Map<String, int>.from(results[0] as Map<String, dynamic>);
          _nearbyReports = _parseReports(results[1] as List<dynamic>);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchData() async {
    await _fetchLocationAndData();
  }

  double? _distanceMeters(Map<String, dynamic> report) {
    final lat = report['latitude'];
    final lon = report['longitude'];
    if (lat == null || lon == null || _currentLat == null || _currentLon == null) {
      return null;
    }
    try {
      return Geolocator.distanceBetween(
        _currentLat!,
        _currentLon!,
        (lat as num).toDouble(),
        (lon as num).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  List<Map<String, dynamic>> get _sortedReports {
    final list = List<Map<String, dynamic>>.from(_nearbyReports);
    switch (_sort) {
      case 'urgent':
        const order = {
          'Submitted': 0,
          'UnderReview': 1,
          'Assigned': 2,
          'InProgress': 3,
          'ReturnedToReporter': 4,
          'Resolved': 5,
          'Rejected': 6,
        };
        list.sort((a, b) => (order[a['status']] ?? 9)
            .compareTo(order[b['status']] ?? 9));
        break;
      case 'nearest':
        list.sort((a, b) {
          final da = _distanceMeters(a);
          final db = _distanceMeters(b);
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
        break;
      case 'latest':
      default:
        list.sort((a, b) {
          final ca = a['createdAt'] as DateTime?;
          final cb = b['createdAt'] as DateTime?;
          if (ca == null && cb == null) return 0;
          if (ca == null) return 1;
          if (cb == null) return -1;
          return cb.compareTo(ca);
        });
        break;
    }
    return list;
  }

  String _relativeTime(Map<String, dynamic> report) {
    final createdAt = report['createdAt'] as DateTime?;
    if (createdAt == null) return report['date']?.toString() ?? '';
    final diff = DateTime.now().difference(createdAt);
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
    return _isArabic ? 'منذ ${diff.inDays} يوم' : '${diff.inDays}d ago';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeroSection(),
            _buildSortRow(),
            const SizedBox(height: AppTokens.s8),
            Expanded(
              child: _isLoading
                  ? _buildLoading()
                  : _nearbyReports.isEmpty
                      ? _buildEmpty()
                      : RefreshIndicator(
                          color: AppTokens.blue600,
                          onRefresh: _fetchLocationAndData,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(
                              AppTokens.s20,
                              0,
                              AppTokens.s20,
                              AppTokens.s24,
                            ),
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              StaggerList(
                                children: [
                                  for (final report in _sortedReports)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          bottom: AppTokens.s12),
                                      child: _buildReportTile(report),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return SizedBox(
      height: 300,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: OrbitHero(
              height: 250,
              moonAngle: 1.5,
              child: _buildHeroContent(),
            ),
          ),
          Positioned(
            left: AppTokens.s20,
            right: AppTokens.s20,
            top: 200,
            child: _buildStatsCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s16,
        AppTokens.s12,
        0,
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
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                  border: Border.all(color: AppTokens.turquoise500, width: 2),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.shield_rounded,
                    size: 20, color: Colors.white),
              ),
              const SizedBox(width: AppTokens.s12),
              Expanded(
                child: Text(
                  _t('أمن الجامعة', 'Campus security'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const LanguageSwitcherButton(),
            ],
          ),
          const SizedBox(height: AppTokens.s16),
          Text(
            _t('لوحة المتابعة', 'Operations board'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTokens.s8),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.place_outlined,
                        size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _locationStatus.isEmpty
                            ? _t('بنجيب موقعك…', 'Fetching location…')
                            : _locationStatus,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _buildHeroIconButton(
                icon: Icons.map_outlined,
                onTap: _openMap,
              ),
              const SizedBox(width: AppTokens.s8),
              _buildHeroIconButton(
                icon: Icons.notifications_none_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationCenterScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: AppTokens.s8),
              _buildHeroIconButton(
                icon: Icons.logout_rounded,
                onTap: () => context.read<AuthProvider>().logout(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroIconButton({required IconData icon, required VoidCallback onTap}) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.s8,
        vertical: AppTokens.s12,
      ),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        boxShadow: AppTokens.floatingShadow,
      ),
      child: Row(
        children: [
          _buildStat(_t('جديد', 'New'), _stats['Submitted'] ?? 0,
              AppTokens.statusNewFg),
          _buildStat(_t('قيد التنفيذ', 'In progress'),
              _stats['InProgress'] ?? 0, AppTokens.statusInProgressFg),
          _buildStat(_t('تم الحل', 'Resolved'), _stats['Resolved'] ?? 0,
              AppTokens.success),
        ],
      ),
    );
  }

  Widget _buildStat(String label, int value, Color color) {
    return Expanded(
      child: Column(
        children: [
          if (_isLoading)
            const SkeletonBox(width: 34, height: 22, radius: AppTokens.s8)
          else
            Text(
              '$value',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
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

  Widget _buildSortRow() {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppTokens.s20,
        right: AppTokens.s12,
        top: AppTokens.s16,
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  HtiChip(
                    label: _t('الأحدث', 'Latest'),
                    selected: _sort == 'latest',
                    onTap: () => setState(() => _sort = 'latest'),
                  ),
                  const SizedBox(width: AppTokens.s8),
                  HtiChip(
                    label: _t('العاجل', 'Urgent'),
                    selected: _sort == 'urgent',
                    onTap: () => setState(() => _sort = 'urgent'),
                  ),
                  const SizedBox(width: AppTokens.s8),
                  HtiChip(
                    label: _t('الأقرب', 'Nearest'),
                    selected: _sort == 'nearest',
                    onTap: () => setState(() => _sort = 'nearest'),
                  ),
                ],
              ),
            ),
          ),
          Pressable(
            onTap: _fetchLocationAndData,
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

  void _openMap() {
    if (_currentLat != null && _currentLon != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OfficerMapScreen(
            reports: _nearbyReports,
            initialLat: _currentLat!,
            initialLon: _currentLon!,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)?.translate('waitForLocation') ??
                _t('استنى ثانية لحد ما نجيب موقعك',
                    'Wait for location to be fetched...'),
          ),
        ),
      );
    }
  }

  Widget _buildReportTile(Map<String, dynamic> report) {
    final status = (report['status'] ?? 'Submitted').toString();
    final color = statusFg(status);
    final distance = _distanceMeters(report);

    return Pressable(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OfficerReportDetailsScreen(reportId: report['id']),
          ),
        ).then((_) => _fetchData());
      },
      child: Container(
        padding: const EdgeInsets.all(AppTokens.s12),
        decoration: BoxDecoration(
          color: AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(color: AppTokens.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppTokens.s4,
              height: AppTokens.iconBox,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppTokens.s4),
              ),
            ),
            const SizedBox(width: AppTokens.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report['title'].toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.text,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppTokens.s4),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined,
                          size: 13, color: AppTokens.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          report['location'].toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTokens.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.s8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.s8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusChip),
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
                      const SizedBox(width: AppTokens.s8),
                      Text(
                        _relativeTime(report),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTokens.textSecondary,
                        ),
                      ),
                      if (distance != null) ...[
                        const SizedBox(width: AppTokens.s8),
                        Text(
                          distance < 1000
                              ? '${distance.round()} ${_t('م', 'm')}'
                              : '${(distance / 1000).toStringAsFixed(1)} ${_t('كم', 'km')}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTokens.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.s8),
            const Icon(Icons.chevron_left_rounded,
                size: 18, color: AppTokens.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        0,
        AppTokens.s20,
        AppTokens.s20,
      ),
      children: const [
        SkeletonBox(height: 96, radius: AppTokens.radiusCard),
        SizedBox(height: AppTokens.s12),
        SkeletonBox(height: 96, radius: AppTokens.radiusCard),
        SizedBox(height: AppTokens.s12),
        SkeletonBox(height: 96, radius: AppTokens.radiusCard),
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
              child: const Icon(Icons.shield_outlined,
                  size: 28, color: AppTokens.blue600),
            ),
            const SizedBox(height: AppTokens.s16),
            Text(
              AppLocalizations.of(context)?.translate('noNearbyReports') ??
                  _t('مفيش بلاغات في نطاقك دلوقتي', 'No reports in your area'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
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
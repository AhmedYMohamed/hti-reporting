import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/constants/report_options.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import '../widgets/language_switcher_button.dart';
import 'security_report_details_screen.dart';

class OfficerMapScreen extends StatelessWidget {
  final List<Map<String, dynamic>> reports;
  final double initialLat;
  final double initialLon;

  const OfficerMapScreen({
    super.key,
    required this.reports,
    required this.initialLat,
    required this.initialLon,
  });

  bool _isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';

  String _statusLabel(BuildContext context, String status) {
    if (_isArabic(context)) return ReportOptions.statusAr[status] ?? status;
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
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(initialLat, initialLon),
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.moi.reporting.app',
              ),
              MarkerLayer(
                markers: reports.map((report) {
                  final lat =
                      (report['latitude'] as num?)?.toDouble() ?? initialLat;
                  final lon =
                      (report['longitude'] as num?)?.toDouble() ?? initialLon;
                  final statusColor = statusFg(report['status']);

                  return Marker(
                    point: LatLng(lat, lon),
                    width: 44,
                    height: 44,
                    child: GestureDetector(
                      onTap: () => _showReportSummary(context, report),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTokens.surface,
                          boxShadow: [
                            BoxShadow(
                              color: statusColor.withValues(alpha: 0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                          border: Border.all(color: statusColor, width: 2.5),
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          color: statusColor,
                          size: 24,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.s16),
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
                        boxShadow: AppTokens.floatingShadow,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.arrow_back_rounded,
                          size: 20, color: AppTokens.text),
                    ),
                  ),
                  const SizedBox(width: AppTokens.s8),
                  Expanded(
                    child: Container(
                      height: AppTokens.iconBox,
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.s12),
                      decoration: BoxDecoration(
                        color: AppTokens.surface,
                        borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                        boxShadow: AppTokens.floatingShadow,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.map_outlined,
                              size: 18, color: AppTokens.blue600),
                          const SizedBox(width: AppTokens.s8),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)
                                      ?.translate('incidentMap') ??
                                  'خريطة البلاغات',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.text,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTokens.s8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTokens.iconBoxBg,
                              borderRadius:
                                  BorderRadius.circular(AppTokens.radiusChip),
                            ),
                            child: Text(
                              '${reports.length}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTokens.blue600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.s8),
                  const LanguageSwitcherButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportSummary(BuildContext context, Map<String, dynamic> report) {
    final loc = AppLocalizations.of(context);
    final statusColor = statusFg(report['status']);
    final rawStatus = (report['status'] ?? 'Submitted').toString();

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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    (report['title'] ?? 'No Title').toString(),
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
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTokens.radiusChip),
                  ),
                  child: Text(
                    _statusLabel(context, rawStatus),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.s8),
            Row(
              children: [
                const Icon(Icons.place_outlined,
                    size: 14, color: AppTokens.textSecondary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    (report['location'] ??
                            loc?.translate('locationUnknown') ??
                            'Unknown Location')
                        .toString(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTokens.textSecondary,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.s20),
            Pressable(
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        OfficerReportDetailsScreen(reportId: report['id']),
                  ),
                );
              },
              child: Container(
                height: AppTokens.buttonHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppTokens.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                  boxShadow: AppTokens.primaryBtnShadow,
                ),
                child: Text(
                  loc?.translate('viewFullDetails') ?? 'عرض التفاصيل',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
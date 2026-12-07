import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'dart:io' as io;

import '../core/constants/buildings.dart';
import '../core/constants/report_options.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/hti_chip.dart';
import '../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../services/location_service.dart';
import '../services/report_service.dart';
import '../widgets/language_switcher_button.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _manualLocationController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = 'maintenance_faults';
  String _selectedBuilding = 'C';
  bool _isAnonymous = false;

  final List<Uint8List> _selectedFileBytes = [];
  final List<String> _selectedFileNames = [];
  bool _isLoading = false;
  bool _useCurrentLocation = true;
  String? _currentLocationText;

  // تسجيل صوتي
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _isTranscribing = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String ar, String en) => _isArabic ? ar : en;

  @override
  void dispose() {
    _recordTimer?.cancel();
    _audioRecorder.dispose();
    _manualLocationController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _snack(String message, {bool error = false, bool warn = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            error ? AppTokens.danger : (warn ? AppTokens.warning : AppTokens.success),
      ),
    );
  }

  // ---------------- الصور والمرفقات ----------------

  Future<void> _pickFile() async {
    final loc = AppLocalizations.of(context);
    final ImagePicker picker = ImagePicker();
    final List<XFile> pickedFiles = await picker.pickMultipleMedia();

    if (pickedFiles.isEmpty) return;

    for (final file in pickedFiles) {
      final bytes = await file.readAsBytes();
      final fileName = file.name;
      final fileSize = await file.length();

      if (_selectedFileNames.contains(fileName)) continue;

      if (_selectedFileNames.length >= 5) {
        _snack(loc?.translate('maxFilesAllowed') ?? 'Maximum 5 files allowed',
            warn: true);
        break;
      }

      const maxFileSize = 10 * 1024 * 1024;
      if (fileSize > maxFileSize) {
        _snack(
            loc?.translate('fileTooLarge') ??
                'File is too large. Max size: 10MB',
            warn: true);
        continue;
      }

      setState(() {
        _selectedFileBytes.add(bytes);
        _selectedFileNames.add(fileName);
      });
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFileBytes.removeAt(index);
      _selectedFileNames.removeAt(index);
    });
  }

  bool _isImageName(String name) {
    final lower = name.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.bmp');
  }

  // ---------------- الموقع ----------------

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      final Position position = await LocationService.getCurrentLocation();
      setState(() {
        _currentLocationText =
            '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _snack(_t('تعذر تحديد الموقع: $e', 'Error getting location: $e'),
          error: true);
    }
  }

  // ---------------- الصوت ----------------

  Future<void> _startRecording() async {
    try {
      if (!kIsWeb) {
        final status = await Permission.microphone.request();
        if (status != PermissionStatus.granted) {
          throw 'Microphone permission denied';
        }
      }

      if (await _audioRecorder.hasPermission()) {
        const config = RecordConfig();
        String recordPath = '';
        if (!kIsWeb) {
          final tempDir = await getTemporaryDirectory();
          recordPath =
              '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        }
        setState(() {
          _isRecording = true;
          _recordSeconds = 0;
        });
        _recordTimer?.cancel();
        _recordTimer = Timer.periodic(const Duration(seconds: 1), (t) {
          if (!mounted) return;
          setState(() => _recordSeconds++);
        });
        await _audioRecorder.start(config, path: recordPath);
      }
    } catch (e) {
      _recordTimer?.cancel();
      if (!mounted) return;
      setState(() => _isRecording = false);
      _snack(_t('تعذر بدء التسجيل: $e', 'Error starting recording: $e'),
          error: true);
    }
  }

  Future<void> _stopRecording() async {
    final loc = AppLocalizations.of(context);
    _recordTimer?.cancel();
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _isTranscribing = true;
      });

      if (path != null) {
        Uint8List audioBytes;
        if (kIsWeb) {
          final response = await http.get(Uri.parse(path));
          audioBytes = response.bodyBytes;
        } else {
          audioBytes = await io.File(path).readAsBytes();
        }

        final auth = context.read<AuthProvider>();
        final transcribedText =
            await ReportService().transcribeVoice(auth.token!, audioBytes);

        setState(() {
          _descriptionController.text =
              '${_descriptionController.text} $transcribedText'.trim();
          _isTranscribing = false;
        });

        _snack(loc?.translate('voiceTranscribedSuccess') ??
            _t('تم تحويل الصوت لنص', 'Voice transcribed successfully'));
      } else {
        setState(() => _isTranscribing = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isTranscribing = false);
      _snack(_t('خطأ في التحويل: $e', 'Transcription error: $e'), error: true);
    }
  }

  // ---------------- الإرسال ----------------

  Future<void> _submitReport() async {
    final loc = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) return;

    if (_useCurrentLocation && _currentLocationText == null) {
      _snack(
        loc?.translate('fetchLocationFirst') ??
            _t('اجلب موقعك الحالي الأول', 'Please fetch current location first'),
        warn: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    final finalLocation = _useCurrentLocation
        ? (_currentLocationText ?? 'Unknown Location')
        : _manualLocationController.text;

    try {
      await ReportService().createReport(
        title: _titleController.text,
        description: _descriptionController.text,
        categoryId: _selectedCategory,
        buildingId: _selectedBuilding,
        token: auth.token!,
        location: finalLocation,
        isAnonymous: _isAnonymous,
        fileBytesList:
            _selectedFileBytes.isNotEmpty ? _selectedFileBytes : null,
        fileNamesList:
            _selectedFileNames.isNotEmpty ? _selectedFileNames : null,
      );

      // تحديث كاش البلاغات في الخلفية
      try {
        await ReportService().getMyReports(auth.token!);
      } catch (_) {}

      if (mounted) {
        _snack(loc?.translate('reportSubmittedSuccess') ??
            _t('تم إرسال البلاغ', 'Report submitted successfully'));
        _formKey.currentState!.reset();
        _manualLocationController.clear();
        setState(() {
          _selectedFileBytes.clear();
          _selectedFileNames.clear();
          _currentLocationText = null;
          _isAnonymous = false;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        var errorMsg = e.toString();
        if (errorMsg.contains('No lawyer linked') ||
            errorMsg.contains('do not have a linked lawyer')) {
          errorMsg = loc?.translate('noLawyerLinkedWarning') ?? errorMsg;
        }
        _snack(errorMsg, error: true);
        setState(() => _isLoading = false);
      }
    }
  }

  // ---------------- الواجهة ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.s20,
                    AppTokens.s4,
                    AppTokens.s20,
                    AppTokens.s24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSectionTitle(_t('تفاصيل البلاغ', 'Report details')),
                      const SizedBox(height: AppTokens.s12),
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        decoration: _decor(
                          hint: _t('عنوان مختصر للمشكلة', 'Short title'),
                          icon: Icons.title_rounded,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)
                                    ?.translate('pleaseEnterTitle') ??
                                _t('اكتب عنوان للبلاغ', 'Please enter a title');
                          }
                          if (value.length < 3) {
                            return AppLocalizations.of(context)
                                    ?.translate('titleMinChars') ??
                                _t('العنوان لازم 3 حروف على الأقل',
                                    'Title must be at least 3 characters');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppTokens.s20),
                      _buildSectionTitle(_t('الفئة', 'Category')),
                      const SizedBox(height: AppTokens.s12),
                      _buildCategoryChips(),
                      const SizedBox(height: AppTokens.s20),
                      _buildSectionTitle(_t('الوصف', 'Description')),
                      const SizedBox(height: AppTokens.s12),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        style: const TextStyle(fontSize: 14, height: 1.6),
                        decoration: _decor(
                          hint: _t('اكتب اللي حصل بالتفصيل…', 'Describe what happened…'),
                          icon: Icons.description_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppLocalizations.of(context)
                                    ?.translate('pleaseEnterDesc') ??
                                _t('اكتب وصف للمشكلة', 'Please enter a description');
                          }
                          if (value.length < 10) {
                            return AppLocalizations.of(context)
                                    ?.translate('descMinChars') ??
                                _t('الوصف لازم 10 حروف على الأقل',
                                    'Description must be at least 10 characters');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppTokens.s12),
                      _buildVoiceRecorder(),
                      const SizedBox(height: AppTokens.s20),
                      _buildSectionTitle(_t('صور أو فيديو', 'Photos or video')),
                      const SizedBox(height: AppTokens.s12),
                      _buildAttachments(),
                      const SizedBox(height: AppTokens.s20),
                      _buildSectionTitle(_t('الموقع', 'Location')),
                      const SizedBox(height: AppTokens.s12),
                      _buildLocation(),
                      const SizedBox(height: AppTokens.s20),
                      _buildSectionTitle(_t('المبنى', 'Building')),
                      const SizedBox(height: AppTokens.s12),
                      _buildBuildingChips(),
                      const SizedBox(height: AppTokens.s16),
                      _buildAnonymousRow(),
                    ],
                  ),
                ),
              ),
              _buildSubmitBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s12,
        AppTokens.s20,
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
                  _t('بلاغ جديد', 'New report'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _t('فورم واحد، من غير خطوات', 'One form, no steps'),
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

  InputDecoration _decor({required String hint, required IconData icon}) {
    final radius = BorderRadius.circular(AppTokens.radiusField);
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppTokens.textSecondary,
      ),
      filled: true,
      fillColor: AppTokens.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppTokens.s16,
        vertical: AppTokens.s16,
      ),
      prefixIcon: Icon(icon, size: 20, color: AppTokens.textSecondary),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.line, width: 1.2),
      ),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.line, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.blue600, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.danger, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppTokens.danger, width: 1.8),
      ),
      errorStyle: const TextStyle(fontSize: 11, color: AppTokens.danger),
    );
  }

  Widget _buildCategoryChips() {
    final loc = AppLocalizations.of(context);
    return Wrap(
      spacing: AppTokens.s8,
      runSpacing: AppTokens.s8,
      children: [
        for (final key in ReportOptions.categories)
          HtiChip(
            label: _isArabic
                ? (ReportOptions.categoryAr[key] ?? key)
                : (loc?.translate('cat_$key') ?? key),
            selected: _selectedCategory == key,
            onTap: () => setState(() => _selectedCategory = key),
          ),
      ],
    );
  }

  Widget _buildBuildingChips() {
    return SizedBox(
      height: AppTokens.chipHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: Building.fallback.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppTokens.s8),
        itemBuilder: (context, index) {
          final b = Building.fallback[index];
          final label = _isArabic ? b.nameAr : b.nameEn;
          return HtiChip(
            label: label,
            selected: _selectedBuilding == b.code,
            onTap: () => setState(() => _selectedBuilding = b.code),
          );
        },
      ),
    );
  }

  Widget _buildVoiceRecorder() {
    final isActive = _isRecording;
    final minutes = (_recordSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_recordSeconds % 60).toString().padLeft(2, '0');

    return Pressable(
      onTap: _isTranscribing
          ? null
          : (isActive ? _stopRecording : _startRecording),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.s16,
          vertical: AppTokens.s12,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? AppTokens.danger.withValues(alpha: 0.06)
              : AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(
            color: isActive ? AppTokens.danger : AppTokens.line,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? AppTokens.danger
                    : AppTokens.turquoise500.withValues(alpha: 0.12),
              ),
              alignment: Alignment.center,
              child: Icon(
                isActive ? Icons.stop_rounded : Icons.mic_none_rounded,
                size: 20,
                color: isActive ? Colors.white : AppTokens.turquoise500,
              ),
            ),
            const SizedBox(width: AppTokens.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isTranscribing
                        ? _t('جاري التحويل لنص…', 'Transcribing…')
                        : (isActive
                            ? _t('جاري التسجيل', 'Recording')
                            : _t('تسجيل صوتي', 'Voice note')),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isActive ? AppTokens.danger : AppTokens.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isActive
                        ? _t('اضغط للإيقاف', 'Tap to stop')
                        : _t('اتكلم ووصف المشكلة', 'Speak and describe the issue'),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isActive) ...[
              _WaveBars(active: isActive),
              const SizedBox(width: AppTokens.s8),
              Text(
                '$minutes:$seconds',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTokens.danger,
                ),
              ),
            ] else if (_isTranscribing)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTokens.blue600,
                ),
              )
            else
              const Icon(Icons.graphic_eq_rounded,
                  size: 20, color: AppTokens.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachments() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedFileNames.isNotEmpty) ...[
          Wrap(
            spacing: AppTokens.s8,
            runSpacing: AppTokens.s8,
            children: [
              for (var i = 0; i < _selectedFileNames.length; i++)
                _buildAttachmentTile(i),
            ],
          ),
          const SizedBox(height: AppTokens.s12),
        ],
        Pressable(
          onTap: _pickFile,
          child: Container(
            height: AppTokens.fieldHeight,
            decoration: BoxDecoration(
              color: AppTokens.surface,
              borderRadius: BorderRadius.circular(AppTokens.radiusField),
              border: Border.all(color: AppTokens.line, width: 1.2),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_a_photo_outlined,
                    size: 20, color: AppTokens.blue600),
                const SizedBox(width: AppTokens.s8),
                Text(
                  _t('أضف صورة أو فيديو', 'Add photo or video'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.blue600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentTile(int index) {
    final name = _selectedFileNames[index];
    final bytes = _selectedFileBytes[index];
    return Stack(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: AppTokens.bg,
            borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
            border: Border.all(color: AppTokens.line),
          ),
          clipBehavior: Clip.antiAlias,
          alignment: Alignment.center,
          child: _isImageName(name)
              ? Image.memory(
                  bytes,
                  width: 84,
                  height: 84,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image_outlined,
                    size: 22,
                    color: AppTokens.textSecondary,
                  ),
                )
              : const Icon(Icons.movie_outlined,
                  size: 24, color: AppTokens.textSecondary),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: Pressable(
            onTap: () => _removeFile(index),
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppTokens.navy900,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.close_rounded,
                  size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocation() {
    return Container(
      padding: const EdgeInsets.all(AppTokens.s12),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppTokens.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              HtiChip(
                label: _t('موقعي الحالي', 'Current location'),
                selected: _useCurrentLocation,
                onTap: () {
                  setState(() {
                    _useCurrentLocation = true;
                    if (_currentLocationText == null) _getCurrentLocation();
                  });
                },
              ),
              const SizedBox(width: AppTokens.s8),
              HtiChip(
                label: _t('أكتبه بنفسي', 'Type it myself'),
                selected: !_useCurrentLocation,
                onTap: () => setState(() => _useCurrentLocation = false),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s12),
          if (_useCurrentLocation)
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTokens.iconBoxBg,
                    borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.my_location_rounded,
                      size: 20, color: AppTokens.blue600),
                ),
                const SizedBox(width: AppTokens.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentLocationText ??
                            _t('لسه ماجبناش موقعك', 'Location not fetched yet'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTokens.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _t('بيتجاب تلقائي من GPS', 'Fetched automatically from GPS'),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Pressable(
                  onTap: _isLoading ? null : _getCurrentLocation,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTokens.bg,
                      borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                    ),
                    alignment: Alignment.center,
                    child: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTokens.blue600,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded,
                            size: 18, color: AppTokens.blue600),
                  ),
                ),
              ],
            )
          else
            TextFormField(
              controller: _manualLocationController,
              style: const TextStyle(fontSize: 14),
              decoration: _decor(
                hint: _t('اكتب المكان (مبنى، معمل، دور)',
                    'Type the place (building, lab, floor)'),
                icon: Icons.edit_location_alt_outlined,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAnonymousRow() {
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
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTokens.iconBoxBg,
              borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.visibility_off_outlined,
                size: 18, color: AppTokens.blue600),
          ),
          const SizedBox(width: AppTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('بلاغ مجهول', 'Anonymous report'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _t('اسمك مش هيظهر لفريق الأمن',
                      'Your name will not be shown to the security team'),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isAnonymous,
            onChanged: (v) => setState(() => _isAnonymous = v),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s12,
        AppTokens.s20,
        AppTokens.s16,
      ),
      decoration: const BoxDecoration(
        color: AppTokens.surface,
        border: Border(top: BorderSide(color: AppTokens.line)),
      ),
      child: Pressable(
        onTap: _isLoading ? null : _submitReport,
        haptic: true,
        child: Container(
          height: AppTokens.buttonHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppTokens.primaryGradient,
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
            boxShadow: AppTokens.primaryBtnShadow,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : Text(
                  AppLocalizations.of(context)?.translate('submitReport') ??
                      _t('إرسال البلاغ', 'Submit report'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}

/// موجات صوت صغيرة بجانب مؤشر التسجيل.
class _WaveBars extends StatelessWidget {
  final bool active;

  const _WaveBars({required this.active});

  @override
  Widget build(BuildContext context) {
    const heights = <double>[8, 14, 20, 12, 18, 10, 16];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final h in heights)
          Container(
            width: 3,
            height: h,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: active ? AppTokens.danger : AppTokens.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}
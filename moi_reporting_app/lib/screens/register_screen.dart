import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/constants/buildings.dart';
import '../core/theme/app_tokens.dart';
import '../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/language_switcher_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _universityIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  XFile? _cardImage;
  Uint8List? _cardBytes;
  String _department = 'هندسة كهربائية وكيميائية';
  bool _obscure = true;

  List<String> get _departments {
    final list = Building.fallback
        .map((b) => b.facultyAr)
        .whereType<String>()
        .where((d) => d.isNotEmpty)
        .toList();
    if (!list.contains('إدارة المعهد')) list.add('إدارة المعهد');
    return list;
  }

  @override
  void dispose() {
    _universityIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickCard() async {
    final loc = AppLocalizations.of(context);
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1800,
      );
      if (picked == null) return;
      Uint8List? bytes;
      try {
        bytes = await picked.readAsBytes();
      } catch (_) {
        bytes = null;
      }
      if (!mounted) return;
      setState(() {
        _cardImage = picked;
        _cardBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc?.translate('couldNotOpenGallery') ??
              'تعذر فتح معرض الصور، جرّب تاني'),
          backgroundColor: AppTokens.danger,
        ),
      );
    }
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppTokens.danger : AppTokens.success,
      ),
    );
  }

  Future<void> _register() async {
    final loc = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;

    if (_cardImage == null || _cardImage!.path.isEmpty) {
      _showMessage(
        loc?.translate('cardRequired') ?? 'صورة كارنيه الجامعة مطلوبة',
        error: true,
      );
      return;
    }

    try {
      await context.read<AuthProvider>().register(
            universityId: _universityIdController.text.trim(),
            password: _passwordController.text,
            cardImagePath: _cardImage!.path,
            email: _emailController.text.trim().isEmpty
                ? null
                : _emailController.text.trim(),
            phoneNumber: _phoneController.text.trim().isEmpty
                ? null
                : _phoneController.text.trim(),
            department: _department,
          );

      _showMessage(
        loc?.translate('registrationSuccess') ??
            'تم إنشاء الحساب — حسابك في انتظار موافقة إدارة المعهد',
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showMessage(
        loc?.translate('registrationFailed', params: {'error': e.toString()}) ??
            'تعذر إنشاء الحساب: ${e.toString()}',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildHeader(loc),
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
                      _buildNotice(),
                      const SizedBox(height: AppTokens.s20),
                      _buildSectionTitle('بيانات الحساب'),
                      const SizedBox(height: AppTokens.s12),
                      TextFormField(
                        controller: _universityIdController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(fontSize: 14),
                        decoration: _decor(
                          hint: loc?.translate('universityId') ?? 'الرقم الجامعي',
                          icon: Icons.badge_outlined,
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? (loc?.translate('pleaseEnterUniversityId') ??
                                    'ادخل الرقم الجامعي')
                                : null,
                      ),
                      const SizedBox(height: AppTokens.s12),
                      _buildDepartmentField(),
                      const SizedBox(height: AppTokens.s12),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(fontSize: 14),
                        decoration: _decor(
                          hint:
                              '${loc?.translate('email') ?? 'البريد الإلكتروني'} (اختياري)',
                          icon: Icons.email_outlined,
                        ),
                      ),
                      const SizedBox(height: AppTokens.s12),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(fontSize: 14),
                        decoration: _decor(
                          hint:
                              '${loc?.translate('phone') ?? 'رقم الموبايل'} (اختياري)',
                          icon: Icons.phone_outlined,
                        ),
                      ),
                      const SizedBox(height: AppTokens.s12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        style: const TextStyle(fontSize: 14),
                        decoration: _decor(
                          hint: loc?.translate('password') ?? 'كلمة السر',
                          icon: Icons.lock_outline_rounded,
                          suffix: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: AppTokens.textSecondary,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (value) => value == null || value.length < 6
                            ? (loc?.translate('passwordTooShort') ??
                                'كلمة السر لازم 6 حروف على الأقل')
                            : null,
                      ),
                      const SizedBox(height: AppTokens.s20),
                      _buildSectionTitle('كارنيه الجامعة'),
                      const SizedBox(height: AppTokens.s4),
                      const Text(
                        'صورة واضحة للكارنيه من وشه — بنستخدمها للتأكد إنك طالب بالمعهد.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppTokens.textSecondary,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: AppTokens.s12),
                      _buildCardPicker(),
                    ],
                  ),
                ),
              ),
              _buildSubmitBar(loc, isLoading),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations? loc) {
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
                  loc?.translate('createAccount') ?? 'إنشاء حساب',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'التسجيل للطلاب فقط',
                  style: TextStyle(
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

  Widget _buildNotice() {
    return Container(
      padding: const EdgeInsets.all(AppTokens.s12),
      decoration: BoxDecoration(
        color: AppTokens.iconBoxBg,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        border: Border.all(color: AppTokens.turquoise500.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 18, color: AppTokens.blue600),
          const SizedBox(width: AppTokens.s8),
          const Expanded(
            child: Text(
              'الحساب بيتفعّل بعد مراجعة كارنيه الجامعة من إدارة المعهد أو الأمن.',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppTokens.text,
                height: 1.7,
              ),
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

  InputDecoration _decor({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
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
      suffixIcon: suffix,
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

  Widget _buildDepartmentField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s12),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusField),
        border: Border.all(color: AppTokens.line, width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(Icons.apartment_outlined,
              size: 20, color: AppTokens.textSecondary),
          const SizedBox(width: AppTokens.s8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _department,
                hint: const Text(
                  'القسم / الشعبة',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.textSecondary,
                  ),
                ),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AppTokens.text,
                ),
                items: _departments
                    .map((d) =>
                        DropdownMenuItem<String>(value: d, child: Text(d)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _department = value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardPicker() {
    final hasCard = _cardImage != null;
    return Pressable(
      onTap: _pickCard,
      child: Container(
        height: 170,
        decoration: BoxDecoration(
          color: AppTokens.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          border: Border.all(
            color: hasCard ? AppTokens.turquoise500 : AppTokens.line,
            width: hasCard ? 1.6 : 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: hasCard
            ? Stack(
                children: [
                  Positioned.fill(child: _buildCardPreview()),
                  Positioned(
                    top: AppTokens.s8,
                    right: AppTokens.s8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.s8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTokens.navy900.withValues(alpha: 0.85),
                        borderRadius:
                            BorderRadius.circular(AppTokens.radiusChip),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded,
                              size: 13, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'تم الاختيار',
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
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppTokens.iconBoxBg,
                      borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.add_photo_alternate_outlined,
                        size: 24, color: AppTokens.blue600),
                  ),
                  const SizedBox(height: AppTokens.s12),
                  const Text(
                    'اضغط لاختيار صورة الكارنيه',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'JPG أو PNG',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTokens.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildCardPreview() {
    if (!kIsWeb && _cardImage != null) {
      return Image.file(
        File(_cardImage!.path),
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => _bytesPreviewOrPlaceholder(),
      );
    }
    return _bytesPreviewOrPlaceholder();
  }

  Widget _bytesPreviewOrPlaceholder() {
    if (_cardBytes != null) {
      return Image.memory(
        _cardBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    }
    return Center(
      child: Text(
        _cardImage?.name ?? 'تم اختيار الصورة',
        style: const TextStyle(color: AppTokens.textSecondary, fontSize: 13),
      ),
    );
  }

  Widget _buildSubmitBar(AppLocalizations? loc, bool isLoading) {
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
        onTap: isLoading ? null : _register,
        haptic: true,
        child: Container(
          height: AppTokens.buttonHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppTokens.primaryGradient,
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
            boxShadow: AppTokens.primaryBtnShadow,
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : Text(
                  loc?.translate('register') ?? 'إنشاء الحساب',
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
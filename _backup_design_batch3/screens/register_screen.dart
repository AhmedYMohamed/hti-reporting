import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/constants/buildings.dart';
import '../core/theme/app_tokens.dart';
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
  String _department = 'Ù‡Ù†Ø¯Ø³Ø© ÙƒÙ‡Ø±Ø¨Ø§Ø¦ÙŠØ© ÙˆÙƒÙŠÙ…ÙŠØ§Ø¦ÙŠØ©';
  bool _obscure = true;

  List<String> get _departments {
    final list = Building.fallback
        .map((b) => b.facultyAr)
        .whereType<String>()
        .where((d) => d.isNotEmpty)
        .toList();
    if (!list.contains('Ø¥Ø¯Ø§Ø±Ø© Ø§Ù„Ù…Ø¹Ù‡Ø¯')) list.add('Ø¥Ø¯Ø§Ø±Ø© Ø§Ù„Ù…Ø¹Ù‡Ø¯');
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
              'ØªØ¹Ø°Ø± ÙØªØ­ Ù…Ø¹Ø±Ø¶ Ø§Ù„ØµÙˆØ±ØŒ Ø¬Ø±Ù‘Ø¨ ØªØ§Ù†ÙŠ'),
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
        loc?.translate('cardRequired') ?? 'ØµÙˆØ±Ø© ÙƒØ§Ø±Ù†ÙŠÙ‡ Ø§Ù„Ø¬Ø§Ù…Ø¹Ø© Ù…Ø·Ù„ÙˆØ¨Ø©',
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
            'ØªÙ… Ø¥Ù†Ø´Ø§Ø¡ Ø§Ù„Ø­Ø³Ø§Ø¨ â€” Ø­Ø³Ø§Ø¨Ùƒ ÙÙŠ Ø§Ù†ØªØ¸Ø§Ø± Ù…ÙˆØ§ÙÙ‚Ø© Ø¥Ø¯Ø§Ø±Ø© Ø§Ù„Ù…Ø¹Ù‡Ø¯',
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showMessage(
        loc?.translate('registrationFailed', params: {'error': e.toString()}) ??
            'ØªØ¹Ø°Ø± Ø¥Ù†Ø´Ø§Ø¡ Ø§Ù„Ø­Ø³Ø§Ø¨: ${e.toString()}',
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
      appBar: AppBar(
        title: Text(loc?.translate('createAccount') ?? 'Ø¥Ù†Ø´Ø§Ø¡ Ø­Ø³Ø§Ø¨'),
        backgroundColor: AppTokens.navy900,
        foregroundColor: Colors.white,
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: LanguageSwitcherButton(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.s24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                loc?.translate('createAccount') ?? 'Ø¥Ù†Ø´Ø§Ø¡ Ø­Ø³Ø§Ø¨ Ø·Ø§Ù„Ø¨',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTokens.s4),
              Text(
                'Ø§Ù„ØªØ³Ø¬ÙŠÙ„ Ù…ØªØ§Ø­ Ù„Ù„Ø·Ù„Ø§Ø¨ ÙÙ‚Ø·ØŒ ÙˆØ§Ù„Ø­Ø³Ø§Ø¨ ÙŠØªÙØ¹Ù‘Ù„ Ø¨Ø¹Ø¯ Ù…Ø±Ø§Ø¬Ø¹Ø© ÙƒØ§Ø±Ù†ÙŠÙ‡ Ø§Ù„Ø¬Ø§Ù…Ø¹Ø©.',
                style: TextStyle(color: AppTokens.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: AppTokens.s24),
              TextFormField(
                controller: _universityIdController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: loc?.translate('universityId') ?? 'Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ',
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? (loc?.translate('pleaseEnterUniversityId') ??
                        'Ø§Ø¯Ø®Ù„ Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ')
                    : null,
              ),
              const SizedBox(height: AppTokens.s16),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Ø§Ù„Ù‚Ø³Ù… / Ø§Ù„Ø´Ø¹Ø¨Ø©',
                  prefixIcon: Icon(Icons.apartment_outlined),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _department,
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
              const SizedBox(height: AppTokens.s16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText:
                      '${loc?.translate('email') ?? 'Ø§Ù„Ø¨Ø±ÙŠØ¯ Ø§Ù„Ø¥Ù„ÙƒØªØ±ÙˆÙ†ÙŠ'} (Ø§Ø®ØªÙŠØ§Ø±ÙŠ)',
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: AppTokens.s16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText:
                      '${loc?.translate('phone') ?? 'Ø±Ù‚Ù… Ø§Ù„Ù…ÙˆØ¨Ø§ÙŠÙ„'} (Ø§Ø®ØªÙŠØ§Ø±ÙŠ)',
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: AppTokens.s16),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: loc?.translate('password') ?? 'ÙƒÙ„Ù…Ø© Ø§Ù„Ø³Ø±',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (value) => value == null || value.length < 6
                    ? (loc?.translate('passwordTooShort') ??
                        'ÙƒÙ„Ù…Ø© Ø§Ù„Ø³Ø± Ù„Ø§Ø²Ù… 6 Ø­Ø±ÙˆÙ Ø¹Ù„Ù‰ Ø§Ù„Ø£Ù‚Ù„')
                    : null,
              ),
              const SizedBox(height: AppTokens.s24),
              Text(
                'ØµÙˆØ±Ø© ÙƒØ§Ø±Ù†ÙŠÙ‡ Ø§Ù„Ø¬Ø§Ù…Ø¹Ø©',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTokens.text,
                ),
              ),
              const SizedBox(height: AppTokens.s8),
              InkWell(
                onTap: _pickCard,
                borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: AppTokens.surface,
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    border: Border.all(
                      color: _cardImage == null
                          ? AppTokens.line
                          : AppTokens.turquoise500,
                      width: _cardImage == null ? 1 : 1.6,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _cardImage == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_photo_alternate_outlined,
                                size: 34, color: AppTokens.blue600),
                            const SizedBox(height: AppTokens.s8),
                            Text(
                              'Ø§Ø¶ØºØ· Ù„Ø§Ø®ØªÙŠØ§Ø± ØµÙˆØ±Ø© Ø§Ù„ÙƒØ§Ø±Ù†ÙŠÙ‡',
                              style: TextStyle(
                                  color: AppTokens.textSecondary, fontSize: 13),
                            ),
                          ],
                        )
                      : _buildCardPreview(),
                ),
              ),
              const SizedBox(height: AppTokens.s24),
              SizedBox(
                height: AppTokens.buttonHeight,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _register,
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: Colors.white),
                        )
                      : Text(
                          loc?.translate('register') ?? 'Ø¥Ù†Ø´Ø§Ø¡ Ø§Ù„Ø­Ø³Ø§Ø¨',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                ),
              ),
              const SizedBox(height: AppTokens.s12),
            ],
          ),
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
        _cardImage?.name ?? 'ØªÙ… Ø§Ø®ØªÙŠØ§Ø± Ø§Ù„ØµÙˆØ±Ø©',
        style: TextStyle(color: AppTokens.textSecondary, fontSize: 13),
      ),
    );
  }
}
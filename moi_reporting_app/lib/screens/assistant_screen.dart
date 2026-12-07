import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_tokens.dart';
import '../core/widgets/hti_chip.dart';
import '../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../services/assistant_service.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatbotService _chatbotService = ChatbotService();
  bool _isLoading = false;

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String ar, String en) => _isArabic ? ar : en;

  List<String> get _suggestedQuestions => _isArabic
      ? const [
          'إزاي أقدم تظلم؟',
          'نسبة الغياب المسموحة كام؟',
          'قواعد الزي والانضباط',
          'مواعيد التسجيل',
        ]
      : const [
          'How do I file an appeal?',
          'What is the allowed absence percentage?',
          'Dress code and conduct rules',
          'Registration dates',
        ];

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSubmitted(String text) async {
    final query = text.trim();
    if (query.isEmpty || _isLoading) return;

    _textController.clear();

    setState(() {
      _messages.add(ChatMessage(text: query, isUser: true));
      _isLoading = true;
    });
    _scrollToBottom();

    final auth = context.read<AuthProvider>();
    final token = auth.token ?? '';

    try {
      final answer = await _chatbotService.sendQuery(
        query: query,
        token: token,
      );

      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(text: answer, isUser: false));
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (!mounted) return;
      final loc = AppLocalizations.of(context);
      final errText = e.toString().replaceAll('Exception: ', '');
      setState(() {
        _messages.add(ChatMessage(
          text: '${loc?.translate('error') ?? _t('خطأ', 'Error')}: $errText',
          isUser: false,
        ));
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _messages.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(
                        AppTokens.s20,
                        AppTokens.s8,
                        AppTokens.s20,
                        AppTokens.s16,
                      ),
                      itemCount: _messages.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _messages.length) {
                          return _buildTypingBubble();
                        }
                        return _buildMessageBubble(_messages[index]);
                      },
                    ),
            ),
            _buildInputComposer(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s12,
        AppTokens.s12,
        AppTokens.s8,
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
            child: const Icon(Icons.menu_book_rounded,
                size: 20, color: AppTokens.blue600),
          ),
          const SizedBox(width: AppTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('مساعد اللائحة', 'Handbook assistant'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _t('بيجاوب من لائحة المعهد وقواعده',
                      'Answers from the institute bylaws'),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (_messages.isNotEmpty)
            Pressable(
              onTap: _clearChat,
              child: Container(
                width: AppTokens.iconBox,
                height: AppTokens.iconBox,
                decoration: BoxDecoration(
                  color: AppTokens.surface,
                  borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
                  border: Border.all(color: AppTokens.line),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.delete_outline_rounded,
                    size: 20, color: AppTokens.textSecondary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s16,
        AppTokens.s20,
        AppTokens.s20,
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTokens.heroGradient,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.auto_awesome_rounded,
                size: 34, color: Colors.white),
          ),
          const SizedBox(height: AppTokens.s16),
          Text(
            _t('اسألني في أي حاجة عن اللائحة', 'Ask me anything in the bylaws'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTokens.text,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTokens.s8),
          Text(
            _t('بجاوب من لائحة المعهد وقواعده الداخلية، ومش بفتي.',
                'I answer from the institute bylaws and internal rules only.'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTokens.textSecondary,
              height: 1.7,
            ),
          ),
          const SizedBox(height: AppTokens.s24),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              _t('أسئلة مقترحة', 'Suggested questions'),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTokens.text,
              ),
            ),
          ),
          const SizedBox(height: AppTokens.s12),
          Wrap(
            spacing: AppTokens.s8,
            runSpacing: AppTokens.s8,
            children: [
              for (final q in _suggestedQuestions)
                HtiChip(
                  label: q,
                  icon: const Icon(Icons.help_outline_rounded,
                      size: 14, color: AppTokens.textSecondary),
                  onTap: () => _handleSubmitted(q),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s8),
      child: Row(
        children: [
          _assistantAvatar(),
          const SizedBox(width: AppTokens.s8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.s16,
              vertical: AppTokens.s12,
            ),
            decoration: BoxDecoration(
              color: AppTokens.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppTokens.radiusCard),
                topRight: Radius.circular(AppTokens.radiusCard),
                bottomLeft: Radius.circular(AppTokens.s4),
                bottomRight: Radius.circular(AppTokens.radiusCard),
              ),
              border: Border.all(color: AppTokens.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTokens.blue600,
                  ),
                ),
                const SizedBox(width: AppTokens.s8),
                Text(
                  _t('بيدور في اللائحة…', 'Searching the bylaws…'),
                  style: const TextStyle(
                    fontSize: 12,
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

  Widget _assistantAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: AppTokens.iconBoxBg,
        borderRadius: BorderRadius.circular(AppTokens.radiusIcon),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.auto_awesome_rounded,
          size: 16, color: AppTokens.blue600),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s4),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            _assistantAvatar(),
            const SizedBox(width: AppTokens.s8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(AppTokens.s12),
              decoration: BoxDecoration(
                color: isUser ? AppTokens.navy900 : AppTokens.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(AppTokens.radiusCard),
                  topRight: const Radius.circular(AppTokens.radiusCard),
                  bottomLeft:
                      Radius.circular(isUser ? AppTokens.radiusCard : AppTokens.s4),
                  bottomRight:
                      Radius.circular(isUser ? AppTokens.s4 : AppTokens.radiusCard),
                ),
                border: isUser ? null : Border.all(color: AppTokens.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    message.text,
                    style: TextStyle(
                      color: isUser ? Colors.white : AppTokens.text,
                      fontSize: 13.5,
                      height: 1.7,
                    ),
                  ),
                  if (!isUser) ...[
                    const SizedBox(height: AppTokens.s8),
                    Row(
                      children: [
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
                            _t('من اللائحة', 'From the bylaws'),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppTokens.blue600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Pressable(
                          onTap: () {
                            Clipboard.setData(
                                ClipboardData(text: message.text));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text(_t('تم نسخ النص', 'Copied')),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.copy_rounded,
                                  size: 13, color: AppTokens.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                _t('نسخ', 'Copy'),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppTokens.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

  Widget _buildInputComposer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.s20,
        AppTokens.s8,
        AppTokens.s20,
        AppTokens.s12,
      ),
      decoration: const BoxDecoration(
        color: AppTokens.bg,
        border: Border(top: BorderSide(color: AppTokens.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: AppTokens.fieldHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s16),
              decoration: BoxDecoration(
                color: AppTokens.surface,
                borderRadius: BorderRadius.circular(AppTokens.radiusField),
                border: Border.all(color: AppTokens.line, width: 1.2),
              ),
              alignment: Alignment.center,
              child: TextField(
                controller: _textController,
                textInputAction: TextInputAction.send,
                onSubmitted: _handleSubmitted,
                minLines: 1,
                maxLines: 4,
                style: const TextStyle(fontSize: 13.5),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText: _t('اكتب سؤالك عن اللائحة…',
                      'Type your question about the bylaws…'),
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTokens.s8),
          Pressable(
            onTap: () => _handleSubmitted(_textController.text),
            haptic: true,
            child: Container(
              width: AppTokens.fieldHeight,
              height: AppTokens.fieldHeight,
              decoration: BoxDecoration(
                gradient: AppTokens.primaryGradient,
                borderRadius: BorderRadius.circular(AppTokens.radiusField),
                boxShadow: AppTokens.primaryBtnShadow,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.send_rounded,
                  size: 20, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
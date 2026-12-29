import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../../core/responsive/responsive.dart';
import '../../reminders/providers/reminders_provider.dart';
import '../services/assistant_command_service.dart';
import '../services/islamic_ai_service.dart';
import '../../../core/ui/appearance_providers.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class _ChatMessage {
  final bool isUser;
  final String text;
  final String provider;
  final bool fallback;

  const _ChatMessage({
    required this.isUser,
    required this.text,
    this.provider = '',
    this.fallback = false,
  });

  Map<String, dynamic> toJson() => {
        'isUser': isUser,
        'text': text,
        'provider': provider,
        'fallback': fallback,
      };

  factory _ChatMessage.fromJson(Map<String, dynamic> json) => _ChatMessage(
        isUser: json['isUser'] == true,
        text: '${json['text'] ?? ''}',
        provider: '${json['provider'] ?? ''}',
        fallback: json['fallback'] == true,
      );
}

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  static const String _historyKey = 'islamic_assistant_history_v1';

  final IslamicAiService _service = IslamicAiService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _sending = false;
  bool _loadingHistory = true;
  bool _speechInitialized = false;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    unawaited(_speech.stop());
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      try {
        await _speech.stop();
      } catch (_) {}
      if (mounted) setState(() => _listening = false);
      return;
    }
    try {
      if (!_speechInitialized) {
        _speechInitialized = await _speech.initialize(
          onStatus: (status) {
            if (mounted &&
                (status == 'done' ||
                    status == 'notListening' ||
                    status == 'unavailable')) {
              setState(() => _listening = false);
            }
          },
          onError: (error) {
            if (mounted) setState(() => _listening = false);
            if (mounted && error.permanent) {
              _speechInitialized = false;
            }
          },
        );
      }
      if (!_speechInitialized) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'التعرف على الصوت غير متاح على هذا الجهاز حالياً',
                style: AppText.amiri(),
              ),
            ),
          );
        }
        return;
      }
      if (mounted) setState(() => _listening = true);
      await _speech.listen(
        localeId: 'ar_SA',
        listenFor: const Duration(seconds: 20),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        onResult: (result) {
          if (!mounted) return;
          final words = result.recognizedWords.trim();
          _controller.text = words;
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
          setState(() {});
          if (result.finalResult && words.isNotEmpty) {
            unawaited(_speech.stop());
            setState(() => _listening = false);
            _sendMessage(words);
          }
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() => _listening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تعذر بدء الإدخال الصوتي، تأكد من إذن الميكروفون',
              style: AppText.amiri(),
            ),
          ),
        );
      }
    }
  }

  Future<({String reply, String? route})> _executeCommand(
    AssistantCommand command,
  ) async {
    switch (command.type) {
      case AssistantActionType.setTheme:
        final notifier = ref.read(userUiPrefsProvider.notifier);
        if (command.themeMode == 'toggle') {
          notifier.toggleTheme();
        } else {
          await notifier.setThemeMode(
            command.themeMode == 'dark' ? ThemeMode.dark : ThemeMode.light,
          );
        }
        return (reply: command.reply, route: null);
      case AssistantActionType.adhanOn:
        final granted = await ref
            .read(remindersProvider.notifier)
            .setAdhanEnabled(true);
        return (
          reply: granted
              ? command.reply
              : '${command.reply}\nملاحظة: لم يتم منح إذن الإشعارات بعد، يمكنك السماح به من إعدادات الجهاز أو من شاشة الأذان والتذكيرات.',
          route: null,
        );
      case AssistantActionType.adhanOff:
        await ref.read(remindersProvider.notifier).setAdhanEnabled(false);
        return (reply: command.reply, route: null);
      case AssistantActionType.addReminder:
        final text = command.reminderText;
        if (text == null || text.trim().isEmpty) {
          return (reply: command.reply, route: null);
        }
        await ref.read(remindersProvider.notifier).addCustomReminder(
              text: text,
              intervalMinutes: command.intervalMinutes ?? 60,
              soundId: command.soundId ?? 'chime_golden',
              enabled: true,
            );
        return (
          reply:
              '${command.reply}\nيمكنك تعديله أو إيقافه أو تغيير صوته من شاشة الأذان والتذكيرات.',
          route: null,
        );
      case AssistantActionType.navigate:
        return (reply: command.reply, route: command.route);
    }
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    final loaded = <_ChatMessage>[];
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List;
        for (final item in list.whereType<Map>()) {
          loaded.add(_ChatMessage.fromJson(Map<String, dynamic>.from(item)));
        }
      } catch (_) {
        // Ignore corrupted history.
      }
    }
    if (!mounted) return;
    setState(() {
      _messages
        ..clear()
        ..addAll(
            loaded.length > 40 ? loaded.sublist(loaded.length - 40) : loaded);
      _loadingHistory = false;
    });
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = _messages.length > 40
        ? _messages.sublist(_messages.length - 40)
        : _messages;
    await prefs.setString(
      _historyKey,
      jsonEncode(trimmed.map((m) => m.toJson()).toList()),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || _sending) return;
    _controller.clear();

    final history = _messages
        .where((m) => m.text.trim().isNotEmpty)
        .map((m) => {
              'role': m.isUser ? 'user' : 'assistant',
              'content': m.text,
            })
        .toList();

    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: text));
      _sending = true;
    });
    _scrollToBottom();

    final command = AssistantCommandService.parse(text);
    if (command != null) {
      final result = await _executeCommand(command);
      if (!mounted) return;
      setState(() {
        _messages.add(
          _ChatMessage(
            isUser: false,
            text: result.reply,
            provider: 'تحكم في التطبيق',
          ),
        );
        _sending = false;
      });
      await _saveHistory();
      _scrollToBottom();
      if (result.route != null && mounted) {
        final route = result.route!;
        if (route == '/') {
          context.go(route);
        } else {
          context.push(route);
        }
      }
      return;
    }

    try {
      final reply = await _service.ask(message: text, history: history);
      if (!mounted) return;
      setState(() {
        _messages.add(
          _ChatMessage(
            isUser: false,
            text: reply.text,
            provider: reply.provider,
            fallback: reply.fallback,
          ),
        );
        _sending = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          const _ChatMessage(
            isUser: false,
            text: 'تعذر الاتصال بالمساعد الآن، حاول مرة أخرى بعد قليل.',
            provider: 'خطأ مؤقت',
            fallback: true,
          ),
        );
        _sending = false;
      });
    }
    _saveHistory();
    _scrollToBottom();
  }

  Future<void> _clearChat() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'مسح المحادثة',
          style: AppText.amiri(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'هل تريد مسح كل رسائل المحادثة؟',
          style: AppText.amiri(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء', style: AppText.amiri()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'مسح',
              style: AppText.amiri(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _messages.clear());
    await _saveHistory();
  }

  Future<void> _openSettingsSheet() async {
    final keys = await _service.loadKeys();
    var offlineOnly = await _service.loadOfflineOnly();
    if (!mounted) return;
    final groqController = TextEditingController(text: keys['groq']);
    final geminiController = TextEditingController(text: keys['gemini']);
    final openRouterController =
        TextEditingController(text: keys['openrouter']);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.surface
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(builder: (sheetContext, setSheetState) {
        final textColor = AppColors.text;
        final muted = AppColors.muted;
        return SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxWidth: Responsive.sheetWidth(sheetContext, max: 620)),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  18,
                  20,
                  MediaQuery.of(sheetContext).viewInsets.bottom + 22,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.vpn_key_rounded,
                            color: AppColors.accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'إعدادات الموديل المجاني',
                            style: AppText.amiri(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: Icon(Icons.close, color: muted),
                        ),
                      ],
                    ),
                    Text(
                      'المساعد يعمل بالإنترنت لاستدعاء موديلات ذكاء اصطناعي مجانية قوية: OpenRouter Free Router / Gemini 2.5 Flash / Groq، '
                      'وبدون مفتاح يحاول تلقائياً LLM7 (gpt-oss:20b) ثم Pollinations. أضف مفتاحاً مجانياً واحداً على الأقل لأفضل جودة '
                      '(Groq أو Google AI Studio أو OpenRouter) — يُحفظ على جهازك فقط. وبدون إنترنت يجيب من المعرفة المحلية.',
                      style: AppText.amiri(
                          fontSize: 14, color: muted, height: 1.6),
                    ),
                    const SizedBox(height: 14),
                    _buildKeyField(
                      sheetContext,
                      controller: groqController,
                      label: 'Groq API Key (مجاني)',
                      hint: 'gsk_...',
                    ),
                    const SizedBox(height: 10),
                    _buildKeyField(
                      sheetContext,
                      controller: geminiController,
                      label: 'Google AI Studio Key (مجاني)',
                      hint: 'AIza...',
                    ),
                    const SizedBox(height: 10),
                    _buildKeyField(
                      sheetContext,
                      controller: openRouterController,
                      label: 'OpenRouter API Key (موديل :free)',
                      hint: 'sk-or-...',
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.accent,
                      title: Text(
                        'وضع العمل دون إنترنت (المساعدة المحلية فقط)',
                        style: AppText.amiri(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      subtitle: Text(
                        'عند التفعيل يجيب المساعد فوراً من المعرفة المحفوظة داخل التطبيق دون أي اتصال بالإنترنت.',
                        style: AppText.amiri(fontSize: 12, color: muted, height: 1.5),
                      ),
                      value: offlineOnly,
                      onChanged: (v) => setSheetState(() => offlineOnly = v),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await _service.saveKeys(
                          groq: groqController.text,
                          gemini: geminiController.text,
                          openrouter: openRouterController.text,
                        );
                        await _service.saveOfflineOnly(offlineOnly);
                        if (offlineOnly) _service.resetNetworkCooldown();
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'تم حفظ إعدادات الموديل المجاني',
                                style: AppText.amiri(fontSize: 15),
                              ),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.save_rounded),
                      label: Text(
                        'حفظ الإعدادات',
                        style: AppText.amiri(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        });
      },
    );
    groqController.dispose();
    geminiController.dispose();
    openRouterController.dispose();
  }

  Widget _buildKeyField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      controller: controller,
      obscureText: true,
      style: TextStyle(
          color: AppColors.text, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: AppText.amiri(fontSize: 14),
        hintStyle: TextStyle(
          color: isDark ? Colors.white38 : Colors.black38,
          fontSize: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = AppColors.scaffoldColor;
    final appBarColor =
        isDark ? AppColors.appBar : AppColors.primary;
    final surface = AppColors.surface;
    final textColor = AppColors.text;
    final muted = AppColors.muted;
    final gold = AppColors.accent;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        centerTitle: true,
        title: ResponsiveAppBarTitle(
          icon: Icons.auto_awesome,
          iconColor: AppColors.accentLight,
          title: 'المساعد الذكي',
          fontSize: 20,
          iconSize: 21,
        ),
        actions: [
          IconButton(
            tooltip: 'إعدادات الموديل المجاني',
            icon: Icon(Icons.vpn_key_rounded, color: AppColors.accentLight),
            onPressed: _openSettingsSheet,
          ),
          IconButton(
            tooltip: 'مسح المحادثة',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _messages.isEmpty ? null : _clearChat,
          ),
          IconButton(
            tooltip: isDark ? 'الوضع الفاتح' : 'الوضع الداكن',
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: AppColors.accentLight,
            ),
            onPressed: () => ref.read(userUiPrefsProvider.notifier).toggleTheme(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loadingHistory
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? _buildWelcome(
                        context, isDark, surface, textColor, muted, gold)
                    : Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 900),
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
                            itemCount: _messages.length + (_sending ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == _messages.length) {
                                return _buildTypingBubble(
                                    isDark, surface, muted);
                              }
                              return _buildMessageBubble(
                                _messages[index],
                                isDark,
                                surface,
                                textColor,
                                muted,
                                gold,
                              );
                            },
                          ),
                        ),
                      ),
          ),
          if (_messages.isNotEmpty) _buildSuggestions(isDark, muted),
          _buildComposer(isDark, surface, textColor, muted, gold),
        ],
      ),
    );
  }

  Widget _buildWelcome(
    BuildContext context,
    bool isDark,
    Color surface,
    Color textColor,
    Color muted,
    Color gold,
  ) {
    return SingleChildScrollView(
      padding: Responsive.pageInsets(context, top: 20, bottom: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/icons/assistant.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.primary,
                    child: Icon(Icons.auto_awesome,
                        color: AppColors.accentLight, size: 46),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'أهلاً بك في مساعد سراج 🌙',
                textAlign: TextAlign.center,
                style: AppText.amiri(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'اسألني عن أساسيات الإسلام، الأدعية، والأذكار، أو اطلب مني التحكم في التطبيق.'
                '\nجرّب: «افتح قسم القرآن»، «فعّل الوضع الليلي»، «فعّل الأذان»، أو «ذكرني كل ساعة بسبحان الله وبحمده».'
                '\nالمساعد مربوط بموديل مجاني بدون مفتاح (LLM7/Pollinations)، ولو تعذر الاتصال يجيبك من المعرفة المحلية.',
                textAlign: TextAlign.center,
                style:
                    AppText.amiri(fontSize: 15, color: muted, height: 1.7),
              ),
              const SizedBox(height: 22),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: IslamicAiService.suggestions.map((suggestion) {
                  return _SuggestionChip(
                    label: suggestion,
                    isDark: isDark,
                    surface: surface,
                    textColor: textColor,
                    gold: gold,
                    onTap: () => _sendMessage(suggestion),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: isDark ? 0.14 : 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.info_outline, size: 17, color: gold),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'المسائل الفقهية الدقيقة يُرجع فيها إلى أهل العلم الموثوقين.',
                        style: AppText.amiri(fontSize: 12.5, color: muted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestions(bool isDark, Color muted) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              for (int index = 0;
                  index < IslamicAiService.suggestions.length;
                  index++) ...[
                if (index > 0) const SizedBox(width: 8),
                Builder(builder: (context) {
                  final suggestion = IslamicAiService.suggestions[index];
                  return Material(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.white,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : AppColors.border,
                      ),
                    ),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: _sending ? null : () => _sendMessage(suggestion),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Text(
                          suggestion,
                          style: AppText.amiri(fontSize: 13, color: muted),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
    _ChatMessage message,
    bool isDark,
    Color surface,
    Color textColor,
    Color muted,
    Color gold,
  ) {
    final isUser = message.isUser;
    final bubbleColor =
        isUser ? gold.withValues(alpha: isDark ? 0.26 : 0.16) : surface;
    final borderColor = isUser
        ? gold.withValues(alpha: 0.55)
        : (isDark
            ? Colors.white.withValues(alpha: 0.08)
            : AppColors.border);

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: math.min(MediaQuery.sizeOf(context).width * 0.86, 720),
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser && message.provider.isNotEmpty) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    message.fallback
                        ? Icons.offline_bolt_outlined
                        : Icons.auto_awesome,
                    size: 13,
                    color: message.fallback ? muted : gold,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      message.provider,
                      style: AppText.amiri(
                        fontSize: 11,
                        color: message.fallback ? muted : gold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
            ],
            SelectableText(
              message.text,
              textDirection: TextDirection.rtl,
              style: AppText.amiri(
                fontSize: 16,
                color: textColor,
                height: 1.75,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingBubble(bool isDark, Color surface, Color muted) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 9),
            Text(
              'سراج يفكر...',
              style: AppText.amiri(fontSize: 13.5, color: muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComposer(
    bool isDark,
    Color surface,
    Color textColor,
    Color muted,
    Color gold,
  ) {
    final canSend = !_sending && _controller.text.trim().isNotEmpty;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: surface,
          border: Border(
            top: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.border,
            ),
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !_sending,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    style: AppText.amiri(fontSize: 16, color: textColor),
                    decoration: InputDecoration(
                      hintText: 'اكتب سؤالك هنا...',
                      hintStyle: AppText.amiri(fontSize: 15, color: muted),
                      filled: true,
                      fillColor: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.10)
                              : AppColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.10)
                              : AppColors.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(
                            color: AppColors.primary, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: _listening ? 'إيقاف الاستماع' : 'الإدخال الصوتي',
                  onPressed: _sending ? null : _toggleListening,
                  icon: Icon(
                    _listening ? Icons.stop_circle_rounded : Icons.mic_rounded,
                    color: _listening ? Colors.redAccent : gold,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 2),
                SizedBox(
                  width: 48,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: canSend ? () => _sendMessage() : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : AppColors.border,
                      foregroundColor: AppColors.onPrimary,
                      padding: EdgeInsets.zero,
                      shape: const CircleBorder(),
                      elevation: 0,
                    ),
                    child: const Icon(Icons.send_rounded, size: 21),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.label,
    required this.isDark,
    required this.surface,
    required this.textColor,
    required this.gold,
    required this.onTap,
  });

  final String label;
  final bool isDark;
  final Color surface;
  final Color textColor;
  final Color gold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      shape: StadiumBorder(
        side: BorderSide(color: gold.withValues(alpha: 0.45)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          child: Text(
            label,
            style: AppText.amiri(
              fontSize: 13.5,
              color: AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}

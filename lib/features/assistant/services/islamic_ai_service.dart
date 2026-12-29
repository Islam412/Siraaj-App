import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Result returned by the Islamic AI assistant.
class AiReply {
  final String text;
  final String provider;
  final bool fallback;

  const AiReply({
    required this.text,
    required this.provider,
    this.fallback = false,
  });
}

/// Provider failure carrying the server-advertised retry window when present.
class _ProviderException implements Exception {
  final int statusCode;
  final int? retryAfterSeconds;

  const _ProviderException(this.statusCode, [this.retryAfterSeconds]);

  @override
  String toString() => 'ProviderException($statusCode, retry: $retryAfterSeconds)';
}

/// Free-first assistant service:
/// 1. Optional free API keys entered by the user (Groq -> Gemini -> OpenRouter).
/// 2. Keyless free models without configuration: LLM7 (gpt-oss:20b) then Pollinations.
/// 3. Local Islamic helper so the assistant still helps offline.
class IslamicAiService {
  static const String groqKeyPref = 'assistant_groq_key';
  static const String geminiKeyPref = 'assistant_gemini_key';
  static const String openRouterKeyPref = 'assistant_openrouter_key';
  static const String offlineOnlyPref = 'assistant_offline_only';

  DateTime? _networkCooldownUntil;

  bool _isNetworkError(Object e) =>
      e is TimeoutException ||
      e is http.ClientException ||
      e.toString().contains('SocketException') ||
      e.toString().contains('Failed host lookup');

  bool get _networkCoolingDown =>
      _networkCooldownUntil != null &&
      DateTime.now().isBefore(_networkCooldownUntil!);

  DateTime? _llm7CooldownUntil;
  DateTime? _pollinationsCooldownUntil;

  bool _isCoolingDown(DateTime? until) =>
      until != null && DateTime.now().isBefore(until);

  static const List<String> suggestions = [
    'ما هي أركان الإسلام؟',
    'افتح قسم القرآن',
    'فعّل الوضع الليلي',
    'فعّل الأذان',
    'ذكرني كل ساعة بسبحان الله وبحمده',
    'علمني خطوات الوضوء والصلاة',
    'اكتب لي دعاءً للأهل',
    'اقترح عليّ حديثاً قصيراً أحفظه',
  ];

  static const String _systemPrompt =
      'أنت "سراج"، مساعد إسلامي ذكي ودود داخل تطبيق سراج. '
      'أجب بالعربية الفصحى الواضحة وبإيجاز ودفء، وقدّم إجابات عملية منظمة بنقاط عند الحاجة. '
      'اعتمد على القرآن الكريم والسنة الصحيحة وما عليه جمهور أهل العلم في الأساسيات، '
      'واذكر الأدلة أو السور والأحاديث عندما تكون واثقاً منها، ولا تختلق نصاً قرآنياً أو حديثاً. '
      'في المسائل الفقهية الخلافية اذكر أن المسألة فيها خلاف وأن الأفضل سؤال أهل العلم الموثوقين في بلد المستخدم. '
      'شجّع المستخدم على الطاعات والأخلاق الحسنة، ولا تقدم فتاوى في النوازل أو الأحكام الشخصية الدقيقة. '
      'يمكنك الإشارة إلى أقسام التطبيق: القرآن الكريم، الأحاديث، الأذكار، الأدعية، القبلة، أوقات الصلاة، الزكاة، المسبحة، الأذان والتذكيرات. '
      'المستخدم يستطيع أيضاً أن يطلب منك بأوامر مباشرة فتح قسم أو تفعيل الوضع الليلي أو تفعيل الأذان أو إضافة تذكير متكرر.';

  Future<Map<String, String>> loadKeys() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'groq': (prefs.getString(groqKeyPref) ?? '').trim(),
      'gemini': (prefs.getString(geminiKeyPref) ?? '').trim(),
      'openrouter': (prefs.getString(openRouterKeyPref) ?? '').trim(),
    };
  }

  Future<void> saveKeys({
    required String groq,
    required String gemini,
    required String openrouter,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(groqKeyPref, groq.trim());
    await prefs.setString(geminiKeyPref, gemini.trim());
    await prefs.setString(openRouterKeyPref, openrouter.trim());
  }

  Future<bool> loadOfflineOnly() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(offlineOnlyPref) ?? false;
  }

  Future<void> saveOfflineOnly(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(offlineOnlyPref, value);
  }

  /// Resets the temporary network cooldown (called when the user explicitly
  /// retries online mode).
  void resetNetworkCooldown() {
    _networkCooldownUntil = null;
  }

  AiReply _localReply(String message) => AiReply(
        text: _localFallback(message),
        provider: 'المساعدة المحلية (بدون إنترنت)',
        fallback: true,
      );

  Future<AiReply> ask({
    required String message,
    required List<Map<String, String>> history,
  }) async {
    final offlineOnly = await loadOfflineOnly();
    if (offlineOnly) return _localReply(message);
    // After a network failure/timeout, answer instantly from the bundled
    // local knowledge instead of making the user wait on each provider.
    if (_networkCoolingDown) return _localReply(message);

    final keys = await loadKeys();
    final recentHistory = history.length > 12
        ? history.sublist(history.length - 12)
        : history;

    if (keys['groq']!.isNotEmpty) {
      try {
        final text = await _callGroq(keys['groq']!, message, recentHistory);
        _networkCooldownUntil = null;
        return AiReply(text: text, provider: 'Groq (مجاني)');
      } catch (e) {
        if (_isNetworkError(e)) {
          _networkCooldownUntil =
              DateTime.now().add(const Duration(seconds: 30));
          return _localReply(message);
        }
        // Try next provider.
      }
    }

    if (keys['gemini']!.isNotEmpty) {
      try {
        final text = await _callGemini(keys['gemini']!, message, recentHistory);
        _networkCooldownUntil = null;
        return AiReply(text: text, provider: 'Gemini 2.5 Flash (مجاني)');
      } catch (e) {
        if (_isNetworkError(e)) {
          _networkCooldownUntil =
              DateTime.now().add(const Duration(seconds: 30));
          return _localReply(message);
        }
        // Try next provider.
      }
    }

    if (keys['openrouter']!.isNotEmpty) {
      try {
        final text = await _callOpenRouter(
          keys['openrouter']!,
          message,
          recentHistory,
        );
        _networkCooldownUntil = null;
        return AiReply(text: text, provider: 'OpenRouter :free');
      } catch (e) {
        if (_isNetworkError(e)) {
          _networkCooldownUntil =
              DateTime.now().add(const Duration(seconds: 30));
          return _localReply(message);
        }
        // Try next provider.
      }
    }

    // Keyless free model #1: LLM7 (gpt-oss:20b) — no key required.
    if (!_isCoolingDown(_llm7CooldownUntil)) {
      try {
        final text = await _callLlm7(message, recentHistory);
        _llm7CooldownUntil = null;
        _networkCooldownUntil = null;
        return AiReply(text: text, provider: 'موديل مجاني قوي دون مفتاح (LLM7 · gpt-oss:20b)');
      } catch (e) {
        if (_isNetworkError(e)) {
          _networkCooldownUntil =
              DateTime.now().add(const Duration(seconds: 30));
          return _localReply(message);
        }
        // Free allowance issue: retry when the server says it resets.
        final retry = e is _ProviderException ? e.retryAfterSeconds : null;
        final wait = (retry ?? 60).clamp(5, 180);
        _llm7CooldownUntil = DateTime.now().add(Duration(seconds: wait));
      }
    }

    // Keyless free model #2: Pollinations (GPT-6 Luna, 1 reply / 45s anonymous).
    if (!_isCoolingDown(_pollinationsCooldownUntil)) {
      try {
        final text = await _callPollinations(message, recentHistory);
        _pollinationsCooldownUntil = null;
        _networkCooldownUntil = null;
        return AiReply(text: text, provider: 'موديل مجاني قوي دون مفتاح (Pollinations · GPT-6 Luna)');
      } catch (e) {
        if (_isNetworkError(e)) {
          _networkCooldownUntil =
              DateTime.now().add(const Duration(seconds: 30));
          return _localReply(message);
        }
        final retry = e is _ProviderException ? e.retryAfterSeconds : null;
        final wait = (retry ?? 45).clamp(5, 120);
        _pollinationsCooldownUntil = DateTime.now().add(Duration(seconds: wait));
      }
    }

    _networkCooldownUntil =
        DateTime.now().add(const Duration(seconds: 30));
    return AiReply(
      text: _localFallback(message),
      provider: 'المساعدة المحلية (بدون إنترنت)',
      fallback: true,
    );
  }

  List<Map<String, String>> _messages(
    String message,
    List<Map<String, String>> history,
  ) {
    return [
      {'role': 'system', 'content': _systemPrompt},
      ...history,
      {'role': 'user', 'content': message},
    ];
  }

  Future<String> _callGroq(
    String key,
    String message,
    List<Map<String, String>> history,
  ) async {
    return _openAiCompatible(
      uri: Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      model: 'llama-3.3-70b-versatile',
      headers: {'Authorization': 'Bearer $key'},
      body: {
        'model': 'llama-3.3-70b-versatile',
        'messages': _messages(message, history),
        'temperature': 0.4,
        'max_tokens': 900,
      },
      timeout: const Duration(seconds: 10),
    );
  }

  Future<String> _callOpenRouter(
    String key,
    String message,
    List<Map<String, String>> history,
  ) async {
    return _openAiCompatible(
      uri: Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
      model: 'openrouter/free',
      headers: {
        'Authorization': 'Bearer $key',
        'HTTP-Referer': 'https://siraaj.app',
        'X-Title': 'Siraaj Assistant',
      },
      body: {
        'model': 'openrouter/free',
        'messages': _messages(message, history),
        'temperature': 0.4,
        'max_tokens': 900,
      },
      timeout: const Duration(seconds: 10),
    );
  }

  Future<String> _callLlm7(
    String message,
    List<Map<String, String>> history,
  ) async {
    return _openAiCompatible(
      uri: Uri.parse('https://api.llm7.io/v1/chat/completions'),
      model: 'gpt-oss:20b',
      headers: {},
      body: {
        'model': 'gpt-oss:20b',
        'messages': _messages(message, history),
        'temperature': 0.4,
        'max_tokens': 900,
      },
      timeout: const Duration(seconds: 10),
    );
  }

  Future<String> _callPollinations(
    String message,
    List<Map<String, String>> history,
  ) async {
    return _openAiCompatible(
      uri: Uri.parse('https://text.pollinations.ai/openai'),
      model: 'openai-fast',
      headers: {},
      body: {
        'model': 'openai-fast',
        'messages': _messages(message, history),
        'temperature': 0.4,
        'max_tokens': 900,
      },
      timeout: const Duration(seconds: 8),
    );
  }

  Future<String> _openAiCompatible({
    required Uri uri,
    required String model,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    required Duration timeout,
  }) async {
    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            ...headers,
          },
          body: jsonEncode(body),
        )
        .timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _ProviderException(
        response.statusCode,
        _parseRetrySeconds(response.body),
      );
    }
    final data = jsonDecode(response.body);
    final choices = data is Map ? data['choices'] : null;
    if (choices is List && choices.isNotEmpty) {
      final message = choices.first is Map ? choices.first['message'] : null;
      final content = message is Map ? message['content'] : null;
      final text = '$content'.trim();
      if (text.isNotEmpty && text != 'null') return text;
    }
    throw Exception('Empty response');
  }

  /// Extracts retry windows like "retry in 25 seconds" / "Retry after 10s"
  /// from a provider error body so cooldowns follow the server's own reset.
  int? _parseRetrySeconds(String body) {
    final patterns = [
      RegExp(r'retry\s+(?:in|after)\s+(\d+)\s*(?:seconds?|secs?|s)\b', caseSensitive: false),
      RegExp(r'wait\s+(\d+)\s*(?:seconds?|secs?|s)\b', caseSensitive: false),
    ];
    for (final pattern in patterns) {
      final match = pattern.firstMatch(body);
      final value = int.tryParse(match?.group(1) ?? '');
      if (value != null && value > 0) return value;
    }
    return null;
  }

  Future<String> _callGemini(
    String key,
    String message,
    List<Map<String, String>> history,
  ) async {
    final contents = <Map<String, dynamic>>[];
    for (final item in [...history, {'role': 'user', 'content': message}]) {
      final role = item['role'] == 'assistant' ? 'model' : 'user';
      final text = (item['content'] ?? '').toString().trim();
      if (text.isEmpty) continue;
      contents.add({
        'role': role,
        'parts': [
          {'text': text},
        ],
      });
    }
    final response = await http
        .post(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
          ),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': key,
          },
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {'text': _systemPrompt},
              ],
            },
            'contents': contents,
            'generationConfig': {
              'temperature': 0.4,
              'maxOutputTokens': 900,
            },
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}');
    }
    final data = jsonDecode(response.body);
    final candidates = data is Map ? data['candidates'] : null;
    if (candidates is List && candidates.isNotEmpty) {
      final content = candidates.first is Map ? candidates.first['content'] : null;
      final parts = content is Map ? content['parts'] : null;
      if (parts is List) {
        final text = parts
            .whereType<Map>()
            .map((p) => '${p['text'] ?? ''}')
            .join()
            .trim();
        if (text.isNotEmpty) return text;
      }
    }
    throw Exception('Empty response');
  }

  String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('?', ' ')
        .replaceAll('؟', ' ')
        .trim();
  }

  String _localFallback(String message) {
    final msg = _normalize(message);

    bool has(List<String> words) => words.any((w) => msg.contains(_normalize(w)));

    if (has(['سلام', 'مرحبا', 'اهلا', 'صباح', 'مساء'])) {
      return 'وعليكم السلام ورحمة الله وبركاته 🌙\nأنا سراج، مساعدك الإسلامي. يسعدني أن أساعدك في:\n• أسئلة عن أساسيات الإسلام والعبادات\n• أدعية وأذكار واقتراحات للطاعة\n• توجيهك لأقسام التطبيق: القرآن، الأحاديث، الأذكار، القبلة، الزكاة\nاكتب سؤالك وسأجيبك بإذن الله.';
    }

    if (has(['من انت', 'مين انت', 'انت مين', 'من أنت'])) {
      return 'أنا "سراج"، مساعد إسلامي داخل تطبيق سراج. أحاول مساعدتك في الأساسيات والذكر والدعاء والتذكير بالخير، وأجيب من المعرفة المحلية لو تعذر الاتصال بالموديل المجاني حالياً.';
    }

    if (has(['اركان الاسلام', 'أركان الإسلام'])) {
      return 'أركان الإسلام خمسة:\n1. شهادة أن لا إله إلا الله وأن محمداً رسول الله.\n2. إقامة الصلاة.\n3. إيتاء الزكاة.\n4. صوم رمضان.\n5. حج البيت لمن استطاع إليه سبيلاً.\nدليلها حديث ابن عمر رضي الله عنهما في الصحيحين.';
    }

    if (has(['وضوء', 'الوضوء'])) {
      return 'خطوات الوضوء بإيجاز:\n1. النية ثم غسل الكفين ثلاثاً.\n2. المضمضة والاستنشاق والمبالغة فيهما لغير الصائم.\n3. غسل الوجه ثلاثاً.\n4. غسل اليدين إلى المرفقين ثلاثاً.\n5. مسح الرأس والأذنين مرة.\n6. غسل الرجلين إلى الكعبين ثلاثاً.\nثم تقول: أشهد أن لا إله إلا الله وأشهد أن محمداً عبده ورسوله.\nوالمسائل التفصيلية يُرجع فيها لأهل العلم الموثوقين.';
    }

    if (has(['كيف اصلي', 'الصلاة', 'اصلي', 'فرض'])) {
      return 'الصلاة خمس فرائض في اليوم والليلة: الفجر، الظهر، العصر، المغرب، العشاء.\nخطوات الصلاة باختصار:\n1. الطهارة واستقبال القبلة والنية.\n2. تكبيرة الإحرام ثم قراءة الفاتحة وما تيسر.\n3. الركوع ثم الرفع منه، ثم السجود ثم الجلوس بين السجدتين.\n4. إتمام الركعات ثم التشهد الأخير والتسليم.\nتطبيق سراج فيه قسم "أوقات الصلاة" و"القبلة" لمساعدتك على ضبط الوقت والاتجاه، ولتفاصيل الأحكام اسأل أهل العلم في بلدك.';
    }

    if (has(['صيام', 'الصيام', 'رمضان'])) {
      return 'صيام رمضان ركن من أركان الإسلام، وهو الإمساك عن المفطرات من طلوع الفجر إلى غروب الشمس بنية.\nمن آداب الصيام: تعجيل الفطر، السحور، ترك اللغو والغيبة، والإكثار من القرآن والدعاء.';
    }

    if (has(['زكاه', 'الزكاه'])) {
      return 'الزكاة ركن من أركان الإسلام، وتجب في أموال مخصوصة بلوغاً للنصاب وحولان الحول. ومقدارها في النقود والذهب والفضة 2.5% بعد استبعاد الديون والحاجات الأساسية.\nتفاصيل الأنواع والأنصبة موجودة أيضاً في قسم "الزكاة" داخل التطبيق، وللحالات الخاصة اسأل جهة فقهية موثوقة.';
    }

    if (has(['حج', 'الحج', 'عمره', 'العمره'])) {
      return 'الحج ركن من أركان الإسلام لمن استطاع إليه سبيلاً مرة في العمر، والعمرة سنة مؤكدة.\nأركان الحج: الإحرام، الوقوف بعرفة، طواف الإفاضة، السعي بين الصفا والمروة، والحلق أو التقصير. ويُتعلم نسك الحج من أهل العلم الموثوقين قبل السفر.';
    }

    if (has(['قران', 'القران', 'قراءه', 'القراءه', 'تلاوه', 'تلاوه'])) {
      return 'فضل قراءة القرآن عظيم؛ قال النبي ﷺ: «خيركم من تعلم القرآن وعلمه» رواه البخاري، وقال ﷺ: «اقرؤوا القرآن فإنه يأتي يوم القيامة شفيعاً لأصحابه» رواه مسلم.\nاجعل لك ورداً يومياً ولو صفحة أو خمس آيات تحافظ عليه. تقدر تستخدم أقسام "القرآن الكريم" و"الورد اليومي" و"التفسير" في التطبيق.';
    }

    if (has(['اذكار', 'الاذكار', 'الصباح', 'المساء', 'ذكر', 'استغفار'])) {
      return 'من أفضل ما تحافظ عليه أذكار الصباح والمساء، ومنها: «سبحان الله وبحمده» مائة مرة، و«أستغفر الله العظيم وأتوب إليه»، و«لا حول ولا قوة إلا بالله».\nفي قسم "أذكار اليوم" بالتطبيق قوائم كاملة بعدادات ومزايا لكل ذكر. اجعل لسانك رطباً بالذكر في كل حال.';
    }

    if (has(['دعاء', 'ادعيه', 'ادعيه', 'ادعيه', 'دعا'])) {
      return 'من أجمع الأدعية: «ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار».\nومنها: «اللهم إني أسألك الهدى والتقى والعفاف والغنى»، و«اللهم أعني على ذكرك وشكرك وحسن عبادتك».\nتجد المزيد في قسم "أدعية مختارة" داخل التطبيق.';
    }

    if (has(['حديث', 'احاديث', 'الاحاديث', 'سنه', 'السنه'])) {
      return 'من الأحاديث الجامعة: «إنما الأعمال بالنيات، وإنما لكل امرئ ما نوى» رواه البخاري ومسلم.\nوقوله ﷺ: «المسلم من سلم المسلمون من لسانه ويده» رواه البخاري.\nتصفح قسم "الأحاديث النبوية" في التطبيق لقراءة المزيد.';
    }

    if (has(['قبله', 'القبله'])) {
      return 'استقبل القبلة في الصلاة، وتقدر تحدد اتجاهها من قسم "القبلة" في التطبيق بعد السماح بالوصول للموقع.';
    }

    if (has(['سبحه', 'تسبيح', 'مسبحه'])) {
      return 'التسبيح من أعظم الذكر؛ أكثر من «سبحان الله»، و«الحمد لله»، و«الله أكبر»، و«لا إله إلا الله». واستخدم قسم "المسبحة" في التطبيق لحفظ العدد.';
    }

    if (has(['توبه', 'استغفار', 'محاسبه', 'ذنب', 'ذنوب'])) {
      return 'باب التوبة مفتوح دائماً؛ قال تعالى: ﴿وَتُوبُوا إِلَى اللَّهِ جَمِيعًا أَيُّهَ الْمُؤْمِنُونَ لَعَلَّكُمْ تُفْلِحُونَ﴾. أكثر من الاستغفار، واقطع الذنب، واعزم على عدم العودة، واجعل مكانه طاعة. وقسم "محاسبة النفس" يساعدك على المتابعة.';
    }

    return 'أنا في وضع المساعدة المحلية حالياً (الموديل المجاني مشغول مؤقتاً أو لا يوجد اتصال)، ويمكنني مساعدتك في:\n• أركان الإسلام، الوضوء، الصلاة، الصيام، الزكاة، الحج\n• فضل القرآن، الأذكار، الأدعية، الأحاديث\n• التحكم في التطبيق: «افتح قسم القرآن»، «فعّل الوضع الليلي»، «فعّل الأذان»، «ذكرني كل ساعة بسبحان الله وبحمده»\n\nالمساعد يحاول تلقائياً موديلات مجانية بدون مفتاح (LLM7 ثم Pollinations). جرّب مرة أخرى بعد دقيقة، أو افتح إعدادات المساعد (زر المفتاح أعلى الشاشة) وأضف مفتاحاً مجانياً من Groq أو Google Studio أو OpenRouter لاستجابة أسرع وأكثر استقراراً.\n\nوللمسائل الفقهية الدقيقة راجع أهل العلم الموثوقين.';
  }
}

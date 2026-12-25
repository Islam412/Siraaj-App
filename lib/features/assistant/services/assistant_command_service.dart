/// Deterministic local command parser that lets the assistant control the app
/// even without internet (open sections, switch theme, toggle Adhan, add
/// recurring dhikr reminders). Anything that is not a command is sent to the
/// AI model as usual.
library;

enum AssistantActionType {
  navigate,
  setTheme,
  adhanOn,
  adhanOff,
  addReminder,
}

class AssistantCommand {
  final AssistantActionType type;
  final String? route;
  final String? themeMode;
  final String? reminderText;
  final int? intervalMinutes;
  final String? soundId;
  final String reply;

  const AssistantCommand({
    required this.type,
    required this.reply,
    this.route,
    this.themeMode,
    this.reminderText,
    this.intervalMinutes,
    this.soundId,
  });
}

class AssistantCommandService {
  const AssistantCommandService._();

  static const List<String> _openVerbs = [
    'افتح',
    'افتحلي',
    'فتح',
    'اذهب',
    'روح',
    'انتقل',
    'خذني',
    'ادخل',
    'عرض',
    'عرض لي',
    'ورني',
    'open',
    'go to',
    'go',
    'navigate',
    'show',
  ];

  static const List<String> _onVerbs = [
    'فعل',
    'شغل',
    'خلي',
    'اجعل',
    'ابدأ',
    'فعل لي',
    'شغل لي',
    'enable',
    'turn on',
    'start',
    'activate',
  ];

  static const List<String> _offVerbs = [
    'اوقف',
    'وقف',
    'عطل',
    'الغي',
    'اغلق',
    'اقفل',
    'الغاء',
    'disable',
    'turn off',
    'stop',
    'deactivate',
  ];

  static const List<String> _changeVerbs = [
    'بدل',
    'غير',
    'حول',
    'قلب',
    'toggle',
    'switch',
    'change',
  ];

  static String normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('؟', ' ')
        .replaceAll('?', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool _hasAny(String text, List<String> needles) {
    for (final needle in needles) {
      if (text.contains(normalize(needle))) return true;
    }
    return false;
  }

  static bool _hasOpenVerb(String n) => _hasAny(n, _openVerbs);
  static bool _hasOnVerb(String n) => _hasAny(n, _onVerbs);
  static bool _hasOffVerb(String n) => _hasAny(n, _offVerbs);
  static bool _hasChangeVerb(String n) => _hasAny(n, _changeVerbs);

  static AssistantCommand? parse(String message) {
    final original = message.trim();
    if (original.isEmpty) return null;
    final n = normalize(original);

    final action = _parseActionCommand(original, n);
    if (action != null) return action;

    final reminder = _parseReminderCommand(original, n);
    if (reminder != null) return reminder;

    final navigation = _parseNavigation(original, n);
    if (navigation != null) return navigation;

    return null;
  }

  static AssistantCommand? _parseActionCommand(String original, String n) {
    // Theme (dark/light) commands.
    final darkWords = [
      'الوضع الليلي',
      'الوضع الداكن',
      'الوضع المظلم',
      'دارك مود',
      'الدارك',
      'dark mode',
      'dark theme',
      'dark',
    ];
    final lightWords = [
      'الوضع الفاتح',
      'الوضع النهاري',
      'الوضع الصباحي',
      'الوضع العادي',
      'لايت مود',
      'light mode',
      'light theme',
      'light',
    ];
    final toggleWords = [
      'بدل الوضع',
      'غير الوضع',
      'قلب الوضع',
      'بدل الثيم',
      'غير الثيم',
      'toggle theme',
      'switch theme',
      'toggle mode',
    ];
    final themeVerb = _hasOpenVerb(n) ||
        _hasOnVerb(n) ||
        _hasOffVerb(n) ||
        _hasChangeVerb(n) ||
        n == normalize('الوضع الليلي') ||
        n == normalize('الوضع الفاتح');
    if (themeVerb &&
        (_hasAny(n, darkWords) ||
            _hasAny(n, lightWords) ||
            _hasAny(n, toggleWords))) {
      if (_hasAny(n, toggleWords) || _hasChangeVerb(n)) {
        if (n == normalize('بدل الوضع الليلي') ||
            n == normalize('غير الوضع الليلي')) {
          return const AssistantCommand(
            type: AssistantActionType.setTheme,
            themeMode: 'light',
            reply: 'تم تبديل الوضع إلى الوضع الفاتح ☀️',
          );
        }
        return const AssistantCommand(
          type: AssistantActionType.setTheme,
          themeMode: 'toggle',
          reply: 'تم تبديل مظهر التطبيق ✨',
        );
      }
      final wantsDark = _hasAny(n, darkWords);
      final turningOff = _hasOffVerb(n);
      final targetDark = wantsDark ? !turningOff : turningOff;
      return AssistantCommand(
        type: AssistantActionType.setTheme,
        themeMode: targetDark ? 'dark' : 'light',
        reply: targetDark
            ? 'تم تفعيل الوضع الليلي 🌙'
            : 'تم تفعيل الوضع الفاتح ☀️',
      );
    }

    // Adhan toggles.
    final mentionsAdhan = n.contains('الاذان') ||
        n.contains('اذان') ||
        n.contains('اذان الفجر') ||
        n.contains('تنبيه الصلاه') ||
        n.contains('تنبيهات الصلاه');
    if (mentionsAdhan && !_hasOpenVerb(n)) {
      if (_hasOffVerb(n)) {
        return const AssistantCommand(
          type: AssistantActionType.adhanOff,
          reply: 'تم إيقاف تنبيه الأذان 🔕',
        );
      }
      if (_hasOnVerb(n)) {
        return const AssistantCommand(
          type: AssistantActionType.adhanOn,
          reply: 'تم تفعيل تنبيه الأذان 🕌 سيأتي التنبيه مع دخول وقت كل صلاة.',
        );
      }
    }
    return null;
  }

  static int? _parseInterval(String n) {
    final text = _toEnglishDigits(n);
    if (text.contains('نصف ساعه') || text.contains('نص ساعه')) return 30;
    if (text.contains('ربع ساعه')) return 15;
    if (text.contains('ساعتين')) return 120;
    if (text.contains('دقيقتين')) return 2;
    if (text.contains('ثلاث ساعات')) return 180;
    if (text.contains('ساعه و')) {
      final both = RegExp(r'(\d+)\s*ساعه\s*و\s*(\d+)\s*دقيق').firstMatch(text);
      if (both != null) {
        final h = int.tryParse(both.group(1) ?? '');
        final m = int.tryParse(both.group(2) ?? '');
        if (h != null && m != null) return (h * 60 + m).clamp(1, 1440);
      }
    }
    final hours = RegExp(r'(?:كل\s*)?(\d+)\s*(?:ساعه|ساعات)').firstMatch(text);
    if (hours != null) {
      final value = int.tryParse(hours.group(1) ?? '');
      if (value != null && value > 0) return (value * 60).clamp(1, 1440);
    }
    final minutes = RegExp(r'(?:كل\s*)?(\d+)\s*(?:دقيقه|دقائق)').firstMatch(text);
    if (minutes != null) {
      final value = int.tryParse(minutes.group(1) ?? '');
      if (value != null && value > 0) return value.clamp(1, 1440);
    }
    final english = RegExp(
      r'every\s+(\d+)\s*(min|mins|minute|minutes|hour|hours|hr|hrs|h)\b',
    ).firstMatch(text);
    if (english != null) {
      final value = int.tryParse(english.group(1) ?? '');
      final unit = english.group(2) ?? '';
      if (value != null && value > 0) {
        final isHour = unit.startsWith('h');
        return (isHour ? value * 60 : value).clamp(1, 1440);
      }
    }
    if (RegExp(r'every\s+hour\b').hasMatch(text) || text.contains('كل ساعه')) {
      return 60;
    }
    if (RegExp(r'every\s+minute\b').hasMatch(text) ||
        text.contains('كل دقيقه')) {
      return 1;
    }
    return null;
  }

  static final List<RegExp> _intervalRegexes = [
    RegExp(r'(?:كل\s+)?(?:نصف|نص)\s+ساعة', unicode: true),
    RegExp(r'(?:كل\s+)?ربع\s+ساعة', unicode: true),
    RegExp(r'(?:كل\s+)?ساعتين', unicode: true),
    RegExp(r'(?:كل\s+)?دقيقتين', unicode: true),
    RegExp(
      r'(?:كل\s+)?\d+\s*(?:دقيقة|دقائق|ساعة|ساعات)(?:\s+و\s*\d+\s*دقيقة)?',
      unicode: true,
    ),
    RegExp(r'(?:كل\s+)?(?:ساعة|دقيقة)', unicode: true),
    RegExp(
      r'every\s+(?:\d+\s*)?(?:minutes?|mins?|hours?|hrs?|h)\b',
      caseSensitive: false,
    ),
  ];

  static String _cleanReminderText(String value) {
    var text = value.trim();
    text = text.replaceFirst(
      RegExp(
        r'^(?:[:：\-–—]\s*|بـ\s*|ب\s+|في\s+|على\s+|عن\s+|بقول\s+|قول\s+|أن\s+|ان\s+|to\s+)',
        unicode: true,
      ),
      '',
    );
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    // Remove trailing punctuation and leading conjunction "ب" attached to a word
    // (e.g. "بسبحان الله" -> "سبحان الله").
    text = text.replaceAll(RegExp(r'[،,.\s]+$'), '');
    if (text.startsWith('ب') && text.length > 2 && !text.startsWith('ب ')) {
      final rest = text.substring(1);
      if (rest.startsWith('سبحان') ||
          rest.startsWith('استغفر') ||
          rest.startsWith('أستغفر') ||
          rest.startsWith('لا ') ||
          rest.startsWith('اللهم') ||
          rest.startsWith('الحمد') ||
          rest.startsWith('سبحانك')) {
        text = rest;
      }
    }
    return text.trim();
  }

  static String? _extractReminderText(String original) {
    final colon = RegExp(r'[:：]').firstMatch(original);
    if (colon != null) {
      var text = original.substring(colon.end).trim();
      for (final regex in _intervalRegexes) {
        text = text.replaceAll(regex, ' ').trim();
      }
      text = _cleanReminderText(text);
      if (text.length >= 2) return text;
    }
    final commandRegex = RegExp(
      r'(?:ذكرني|ذكرنى|أضف\s+تذكير(?:اً|ا)?|اضف\s+تذكير(?:اً|ا)?|ضيف\s+تذكير(?:اً|ا)?|أنشئ\s+تذكير(?:اً|ا)?|انشئ\s+تذكير(?:اً|ا)?|سوي\s+تذكير|اعمل\s+تذكير|remind\s+me(?:\s+to)?)',
      unicode: true,
      caseSensitive: false,
    );
    final commandMatch = commandRegex.firstMatch(original);
    for (final regex in _intervalRegexes) {
      final match = regex.firstMatch(original);
      if (match == null) continue;
      final after = _cleanReminderText(original.substring(match.end));
      if (after.length >= 2) return after;
      final start = commandMatch?.end ?? 0;
      if (match.start > start) {
        final before = _cleanReminderText(
          original.substring(start, match.start),
        );
        if (before.length >= 2) return before;
      }
    }
    return null;
  }

  static AssistantCommand? _parseReminderCommand(String original, String n) {
    final hasRemindPhrase = n.contains('ذكرني') ||
        n.contains('ذكرنى') ||
        n.contains('remind me') ||
        ((_hasAny(n, ['اضف', 'ضيف', 'انشئ', 'سوي', 'اعمل', 'create', 'add'])) &&
            _hasAny(n, ['تذكير', 'تنبيه', 'reminder']));
    if (!hasRemindPhrase) return null;

    final mentionsSalawat = _hasAny(n, [
      'الصلاة على النبي',
      'الصلاه علي النبي',
      'صل على النبي',
      'صلى الله عليه وسلم',
      'salawat',
      'durood',
    ]);
    final interval = _parseInterval(n) ?? 60;
    if (mentionsSalawat) {
      return AssistantCommand(
        type: AssistantActionType.addReminder,
        reminderText: 'اللهم صل وسلم على نبينا محمد ﷺ',
        intervalMinutes: interval,
        soundId: 'salawat_voice',
        reply:
            'تمت إضافة تذكير بالصلاة على النبي ﷺ كل ${_intervalLabel(interval)} مع صوت الصلاة على النبي.',
      );
    }

    final text = _extractReminderText(original);
    if (text == null || text.length < 2) {
      return const AssistantCommand(
        type: AssistantActionType.addReminder,
        reply:
            'أخبرني بنص الذكر والمدة، مثال: "ذكرني كل ساعة بسبحان الله وبحمده".',
      );
    }
    final normalizedText = normalize(text);
    final isSalawatText = normalizedText.contains('صل') &&
        (normalizedText.contains('النبي') || normalizedText.contains('محمد'));
    return AssistantCommand(
      type: AssistantActionType.addReminder,
      reminderText: text,
      intervalMinutes: interval,
      soundId: isSalawatText ? 'salawat_voice' : 'chime_golden',
      reply:
          'تمت إضافة تذكير: "$text" كل ${_intervalLabel(interval)}.',
    );
  }

  static String _intervalLabel(int minutes) {
    if (minutes < 60) return '$minutes دقيقة';
    if (minutes == 60) return 'ساعة';
    if (minutes == 120) return 'ساعتين';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (m == 0) return '$h ساعات';
    return '$h ساعة و$m دقيقة';
  }

  static const List<(List<String>, String, String)> _routeTargets = [
    (
      ['قارئ القران', 'قراءه القران', 'المصحف', 'quran reader'],
      '/quran-reader',
      'قارئ القرآن',
    ),
    (['التفسير', 'tafsir'], '/tafsir', 'التفسير'),
    (['التجويد', 'tajweed'], '/tajweed', 'التجويد'),
    (
      ['الحفظ', 'حفظ القران', 'التسميع', 'memorization'],
      '/memorization',
      'حفظ القرآن',
    ),
    (
      ['الورد اليومي', 'متابعه القران', 'quran tracker'],
      '/quran-tracker',
      'متابعة الورد اليومي',
    ),
    (['فضائل الاعمال', 'فضائل'], '/fadael', 'فضائل الأعمال'),
    (
      ['القران', 'قران', 'quran'],
      '/quran',
      'القرآن الكريم',
    ),
    (
      ['التذكيرات', 'الاذان والتذكيرات', 'التنبيهات', 'المنبه', 'الاذان', 'reminders'],
      '/reminders',
      'الأذان والتذكيرات',
    ),
    (
      ['مواقيت الصلاه', 'اوقات الصلاه', 'الصلاه', 'prayer'],
      '/prayer',
      'أوقات الصلاة',
    ),
    (['القبله', 'qibla'], '/qibla', 'القبلة'),
    (['الاذكار', 'اذكار', 'azkar'], '/azkar', 'أذكار اليوم'),
    (['المسبحه', 'السبحه', 'tasbih'], '/tasbih', 'المسبحة'),
    (['الاحاديث', 'الحديث', 'hadith'], '/hadith', 'الأحاديث'),
    (['الادعيه', 'الدعاء', 'duas'], '/duas', 'الأدعية'),
    (['الزكاه', 'حاسبه الزكاه', 'zakat'], '/zakat', 'الزكاة'),
    (['التقويم', 'calendar'], '/calendar', 'التقويم الهجري'),
    (['قصص الانبياء', 'القصص', 'stories'], '/stories', 'قصص الأنبياء'),
    (['الكتب', 'المكتبه', 'books'], '/books', 'الكتب'),
    (['الاذاعه', 'radio'], '/radio', 'الإذاعة'),
    (['البودكاست', 'podcast'], '/podcast', 'البودكاست'),
    (['المحاضرات', 'lectures'], '/lectures', 'المحاضرات'),
    (['اسماء الله', 'اسماء الله الحسني', 'asma'], '/asma-allah', 'أسماء الله الحسنى'),
    (['محاسبه النفس', 'المحاسبه', 'muhasaba'], '/muhasaba', 'محاسبة النفس'),
    (['المساعد', 'المساعد الذكي', 'assistant'], '/assistant', 'المساعد الذكي'),
    (['تواصل', 'اتصل بالمطور', 'contact'], '/contact', 'تواصل مع المطور'),
    (['المزامنه', 'مزامنه الاجهزه', 'sync'], '/sync', 'المزامنة بين الأجهزة'),
    (['لوحه التحكم', 'الاداره', 'dashboard', 'admin'], '/dashboard', 'لوحة التحكم'),
    (['الرئيسيه', 'الرئيسية', 'home'], '/', 'الرئيسية'),
  ];

  static AssistantCommand? _parseNavigation(String original, String n) {
    if (!_hasOpenVerb(n)) return null;
    // Avoid opening a section when asking a question (e.g. "ما حكم ...").
    if (n.startsWith('ما ') ||
        n.startsWith('هل ') ||
        n.startsWith('كيف ') ||
        n.startsWith('متى ') ||
        n.startsWith('لماذا ')) {
      return null;
    }
    // Matching the longest keywords first keeps specific sections (e.g.
    // "قارئ القرآن") from being captured by generic ones ("القرآن").
    final sorted = [..._routeTargets]..sort(
        (a, b) => b.$1
            .map(normalize)
            .reduce((x, y) => x.length > y.length ? x : y)
            .length
            .compareTo(a.$1
                .map(normalize)
                .reduce((x, y) => x.length > y.length ? x : y)
                .length),
      );
    for (final target in sorted) {
      if (_hasAny(n, target.$1)) {
        return AssistantCommand(
          type: AssistantActionType.navigate,
          route: target.$2,
          reply: 'جارٍ فتح ${target.$3}...',
        );
      }
    }
    return null;
  }

  static String _toEnglishDigits(String input) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final aIndex = arabic.indexOf(ch);
      final pIndex = persian.indexOf(ch);
      if (aIndex >= 0) {
        buffer.write(aIndex);
      } else if (pIndex >= 0) {
        buffer.write(pIndex);
      } else {
        buffer.write(ch);
      }
    }
    return buffer.toString();
  }
}

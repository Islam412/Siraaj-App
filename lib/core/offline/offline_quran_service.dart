import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Fully offline Quran + Tafsir (Muyassar) + bundled short-surah recitations.
///
/// Data lives under `assets/quran/` and `assets/audio/`, so reading, tafsir,
/// memorization and audio work without any internet connection.
class OfflineQuranService {
  static Map<String, dynamic>? _quranData;
  static Map<String, dynamic>? _tafsirData;

  /// Surahs bundled with per-ayah audio (`assets/audio/quran/<global>.mp3`)
  /// and full-surah audio (`assets/audio/surahs/<surah>.mp3`).
  static const Set<int> bundledAudioSurahs = {
    1,
    103,
    108,
    109,
    110,
    112,
    113,
    114,
  };

  static Future<void> _ensureLoaded() async {
    if (_quranData == null) {
      final raw = await rootBundle.loadString('assets/quran/quran_uthmani.json');
      final decoded = jsonDecode(raw);
      _quranData = Map<String, dynamic>.from(decoded['data'] as Map);
    }
    if (_tafsirData == null) {
      final raw = await rootBundle.loadString('assets/quran/tafsir_muyassar.json');
      final decoded = jsonDecode(raw);
      _tafsirData = Map<String, dynamic>.from(decoded['data'] as Map);
    }
  }

  static Future<List<Map<String, dynamic>>> surahList() async {
    await _ensureLoaded();
    final surahs = (_quranData!['surahs'] as List);
    return surahs.map((raw) {
      final s = Map<String, dynamic>.from(raw as Map);
      final ayahs = (s['ayahs'] as List?) ?? const [];
      return {
        'number': s['number'],
        'name': s['name'],
        'englishName': s['englishName'],
        'englishNameTranslation': s['englishNameTranslation'],
        'revelationType': s['revelationType'],
        'numberOfAyahs': ayahs.length,
      };
    }).toList();
  }

  static Future<List<dynamic>> ayahs(int surahNumber) async {
    await _ensureLoaded();
    final surahs = (_quranData!['surahs'] as List);
    final surah = surahs.firstWhere(
      (s) => (s as Map)['number'] == surahNumber,
      orElse: () => surahs.first,
    ) as Map;
    return List<dynamic>.from((surah['ayahs'] as List?) ?? const []);
  }

  static Future<List<dynamic>> tafsirAyahs(int surahNumber) async {
    await _ensureLoaded();
    final surahs = (_tafsirData!['surahs'] as List);
    final surah = surahs.firstWhere(
      (s) => (s as Map)['number'] == surahNumber,
      orElse: () => surahs.first,
    ) as Map;
    return List<dynamic>.from((surah['ayahs'] as List?) ?? const []);
  }

  static Future<String> tafsirFor(int surahNumber, int ayahNumber) async {
    final list = await tafsirAyahs(surahNumber);
    for (final item in list) {
      final m = item as Map;
      if (m['numberInSurah'] == ayahNumber || m['number'] == ayahNumber) {
        return '${m['text'] ?? ''}';
      }
    }
    return 'التفسير غير متوفر لهذه الآية';
  }

  static Future<int?> globalAyahNumber(int surahNumber, int ayahInSurah) async {
    final list = await ayahs(surahNumber);
    for (var i = 0; i < list.length; i++) {
      final m = list[i] as Map;
      if ((m['numberInSurah'] ?? (i + 1)) == ayahInSurah) {
        return int.tryParse('${m['number']}') ?? (i + 1);
      }
    }
    return null;
  }

  /// Asset path (relative to `assets/`) for per-ayah recitation if bundled.
  static String? audioAssetFor(int surahNumber, int ayahInSurah) {
    if (!bundledAudioSurahs.contains(surahNumber)) return null;
    // Compute global ayah number synchronously from surah order/offset table
    // stored lazily after first async load; fallback to per-surah offset map.
    final global = _globalNumberFor(surahNumber, ayahInSurah);
    if (global == null) return null;
    return 'audio/quran/$global.mp3';
  }

  /// Asset path (relative to `assets/`) for a full bundled surah.
  static String? surahAudioAsset(int surahNumber) {
    if (!bundledAudioSurahs.contains(surahNumber)) return null;
    return 'audio/surahs/$surahNumber.mp3';
  }

  /// Offsets of the first ayah number for the bundled surahs.
  static const Map<int, int> _surahStartAyah = {
    1: 1,
    103: 6177,
    108: 6205,
    109: 6208,
    110: 6214,
    112: 6222,
    113: 6226,
    114: 6231,
  };

  static int? _globalNumberFor(int surah, int ayahInSurah) {
    final start = _surahStartAyah[surah];
    if (start == null || ayahInSurah < 1) return null;
    return start + ayahInSurah - 1;
  }

  /// Returns list of bundled surah metadata for offline audio players.
  static Future<List<Map<String, dynamic>>> bundledSurahs() async {
    final all = await surahList();
    return all.where((s) => bundledAudioSurahs.contains(s['number'])).toList();
  }
}

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContentState {
  final List<Map<String, String>> announcements;
  final List<Map<String, String>> hadiths;
  final List<Map<String, String>> azkar;

  const ContentState({
    this.announcements = const [],
    this.hadiths = const [],
    this.azkar = const [],
  });

  bool get isEmpty =>
      announcements.isEmpty && hadiths.isEmpty && azkar.isEmpty;
}

class ContentNotifier extends StateNotifier<ContentState> {
  ContentNotifier() : super(const ContentState()) {
    _load();
  }

  static const String _announcementsKey = 'siraaj_content_announcements_v1';
  static const String _hadithsKey = 'siraaj_content_hadiths_v1';
  static const String _azkarKey = 'siraaj_content_azkar_v1';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = ContentState(
      announcements: _decode(prefs.getString(_announcementsKey)),
      hadiths: _decode(prefs.getString(_hadithsKey)),
      azkar: _decode(prefs.getString(_azkarKey)),
    );
  }

  List<Map<String, String>> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry('$k', '$v')))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_announcementsKey, jsonEncode(state.announcements));
    await prefs.setString(_hadithsKey, jsonEncode(state.hadiths));
    await prefs.setString(_azkarKey, jsonEncode(state.azkar));
  }

  Future<void> addAnnouncement({
    required String title,
    required String body,
    String emoji = '📣',
  }) async {
    state = ContentState(
      announcements: [
        ...state.announcements,
        {
          'id': _newId(),
          'emoji': emoji.trim().isEmpty ? '📣' : emoji.trim(),
          'title': title.trim(),
          'body': body.trim(),
          'createdAt': DateTime.now().toIso8601String(),
        },
      ],
      hadiths: state.hadiths,
      azkar: state.azkar,
    );
    await _persist();
  }

  Future<void> updateAnnouncement(
    String id, {
    required String title,
    required String body,
    String emoji = '📣',
  }) async {
    state = ContentState(
      announcements: state.announcements
          .map((e) => e['id'] == id
              ? {
                  ...e,
                  'emoji': emoji.trim().isEmpty ? '📣' : emoji.trim(),
                  'title': title.trim(),
                  'body': body.trim(),
                }
              : e)
          .toList(),
      hadiths: state.hadiths,
      azkar: state.azkar,
    );
    await _persist();
  }

  Future<void> deleteAnnouncement(String id) async {
    state = ContentState(
      announcements: state.announcements.where((e) => e['id'] != id).toList(),
      hadiths: state.hadiths,
      azkar: state.azkar,
    );
    await _persist();
  }

  Future<void> addHadith({
    required String title,
    required String text,
    required String narrator,
    required String source,
  }) async {
    state = ContentState(
      announcements: state.announcements,
      hadiths: [
        ...state.hadiths,
        {
          'id': _newId(),
          'title': title.trim(),
          'text': text.trim(),
          'narrator': narrator.trim(),
          'source': source.trim().isEmpty ? 'متفق عليه' : source.trim(),
          'createdAt': DateTime.now().toIso8601String(),
        },
      ],
      azkar: state.azkar,
    );
    await _persist();
  }

  Future<void> updateHadith(
    String id, {
    required String title,
    required String text,
    required String narrator,
    required String source,
  }) async {
    state = ContentState(
      announcements: state.announcements,
      hadiths: state.hadiths
          .map((e) => e['id'] == id
              ? {
                  ...e,
                  'title': title.trim(),
                  'text': text.trim(),
                  'narrator': narrator.trim(),
                  'source': source.trim().isEmpty ? 'متفق عليه' : source.trim(),
                }
              : e)
          .toList(),
      azkar: state.azkar,
    );
    await _persist();
  }

  Future<void> deleteHadith(String id) async {
    state = ContentState(
      announcements: state.announcements,
      hadiths: state.hadiths.where((e) => e['id'] != id).toList(),
      azkar: state.azkar,
    );
    await _persist();
  }

  Future<void> addZikr({
    required String title,
    required String arabic,
    required String count,
    required String virtue,
  }) async {
    state = ContentState(
      announcements: state.announcements,
      hadiths: state.hadiths,
      azkar: [
        ...state.azkar,
        {
          'id': _newId(),
          'text': title.trim(),
          'arabic': arabic.trim(),
          'count': (int.tryParse(count.trim()) ?? 1).clamp(1, 1000).toString(),
          'virtue': virtue.trim(),
          'createdAt': DateTime.now().toIso8601String(),
        },
      ],
    );
    await _persist();
  }

  Future<void> updateZikr(
    String id, {
    required String title,
    required String arabic,
    required String count,
    required String virtue,
  }) async {
    state = ContentState(
      announcements: state.announcements,
      hadiths: state.hadiths,
      azkar: state.azkar
          .map((e) => e['id'] == id
              ? {
                  ...e,
                  'text': title.trim(),
                  'arabic': arabic.trim(),
                  'count': (int.tryParse(count.trim()) ?? 1).clamp(1, 1000).toString(),
                  'virtue': virtue.trim(),
                }
              : e)
          .toList(),
    );
    await _persist();
  }

  Future<void> deleteZikr(String id) async {
    state = ContentState(
      announcements: state.announcements,
      hadiths: state.hadiths,
      azkar: state.azkar.where((e) => e['id'] != id).toList(),
    );
    await _persist();
  }
}

final contentProvider =
    StateNotifierProvider<ContentNotifier, ContentState>((ref) {
  return ContentNotifier();
});

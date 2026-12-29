import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/asma_allah/data/asma_allah_data.dart';
import '../../features/azkar/data/azkar_data.dart';
import '../../features/books/data/book_data.dart';
import '../../features/dua/data/dua_data.dart';
import '../../features/hadith/data/hadith_data.dart';
import '../../features/lectures/data/lecture_data.dart';
import '../../features/muhasaba/data/muhasaba_data.dart';
import '../../features/podcast/data/podcast_data.dart';
import '../../features/prayer/data/cities_data.dart';
import '../../features/quran/data/qiraat_data.dart';
import '../../features/quran/data/reciters_data.dart';
import '../../features/quran/data/tafsir_data.dart';
import '../../features/quran_tracker/data/quran_tracker_data.dart';
import '../../features/radio/data/radio_data.dart';
import '../../features/stories/data/stories_data.dart';
import '../../features/videos/data/video_data.dart';
import '../../features/zakat/data/zakat_data.dart';
import '../auth/auth_models.dart';
import '../auth/auth_providers.dart';
import '../sync/sync_client.dart';
import '../sync/sync_client_provider.dart';
import 'contact_links_data.dart';

/// All editable app content. Every collection is seeded from the bundled
/// defaults on first run and can then be managed from the admin dashboard and
/// synced to every device (working fully offline with a sync outbox).
class ContentState {
  final bool loaded;
  final List<Map<String, String>> announcements;
  final List<Map<String, String>> hadiths;
  final List<Map<String, String>> azkar;
  final List<Map<String, String>> books;
  final List<Map<String, String>> lectures;
  final List<Map<String, String>> podcasts;
  final List<Map<String, String>> radio;
  final List<Map<String, String>> stories;
  final List<Map<String, String>> videos;
  final List<Map<String, String>> contactLinks;
  final List<Map<String, String>> hadithCategories;
  final List<Map<String, String>> hadithLibrary;
  final List<Map<String, String>> azkarCategories;
  final List<Map<String, String>> azkarLibrary;
  final List<Map<String, String>> duas;
  final List<Map<String, String>> asmaAllah;
  final List<Map<String, String>> muhasaba;
  final List<Map<String, String>> zakat;
  final List<Map<String, String>> cities;
  final List<Map<String, String>> reciters;
  final List<Map<String, String>> qiraat;
  final List<Map<String, String>> tafsirBooks;
  final List<Map<String, String>> khatamPlans;

  const ContentState({
    this.loaded = false,
    this.announcements = const [],
    this.hadiths = const [],
    this.azkar = const [],
    this.books = const [],
    this.lectures = const [],
    this.podcasts = const [],
    this.radio = const [],
    this.stories = const [],
    this.videos = const [],
    this.contactLinks = const [],
    this.hadithCategories = const [],
    this.hadithLibrary = const [],
    this.azkarCategories = const [],
    this.azkarLibrary = const [],
    this.duas = const [],
    this.asmaAllah = const [],
    this.muhasaba = const [],
    this.zakat = const [],
    this.cities = const [],
    this.reciters = const [],
    this.qiraat = const [],
    this.tafsirBooks = const [],
    this.khatamPlans = const [],
  });

  bool get isEmpty => announcements.isEmpty &&
      hadiths.isEmpty &&
      azkar.isEmpty &&
      ContentNotifier.libraryCollections
          .every((collection) => itemsFor(collection).isEmpty);

  int get libraryCount => ContentNotifier.libraryCollections
      .fold<int>(0, (sum, collection) => sum + itemsFor(collection).length);

  List<Map<String, String>> itemsFor(String collection) {
    switch (collection) {
      case 'announcements':
        return announcements;
      case 'hadiths':
        return hadiths;
      case 'azkar':
        return azkar;
      case 'books':
        return books;
      case 'lectures':
        return lectures;
      case 'podcasts':
        return podcasts;
      case 'radio':
        return radio;
      case 'stories':
        return stories;
      case 'videos':
        return videos;
      case 'contactLinks':
        return contactLinks;
      case 'hadithCategories':
        return hadithCategories;
      case 'hadithLibrary':
        return hadithLibrary;
      case 'azkarCategories':
        return azkarCategories;
      case 'azkarLibrary':
        return azkarLibrary;
      case 'duas':
        return duas;
      case 'asmaAllah':
        return asmaAllah;
      case 'muhasaba':
        return muhasaba;
      case 'zakat':
        return zakat;
      case 'cities':
        return cities;
      case 'reciters':
        return reciters;
      case 'qiraat':
        return qiraat;
      case 'tafsirBooks':
        return tafsirBooks;
      case 'khatamPlans':
        return khatamPlans;
      default:
        return const [];
    }
  }

  ContentState copyWith({
    bool? loaded,
    List<Map<String, String>>? announcements,
    List<Map<String, String>>? hadiths,
    List<Map<String, String>>? azkar,
    List<Map<String, String>>? books,
    List<Map<String, String>>? lectures,
    List<Map<String, String>>? podcasts,
    List<Map<String, String>>? radio,
    List<Map<String, String>>? stories,
    List<Map<String, String>>? videos,
    List<Map<String, String>>? contactLinks,
    List<Map<String, String>>? hadithCategories,
    List<Map<String, String>>? hadithLibrary,
    List<Map<String, String>>? azkarCategories,
    List<Map<String, String>>? azkarLibrary,
    List<Map<String, String>>? duas,
    List<Map<String, String>>? asmaAllah,
    List<Map<String, String>>? muhasaba,
    List<Map<String, String>>? zakat,
    List<Map<String, String>>? cities,
    List<Map<String, String>>? reciters,
    List<Map<String, String>>? qiraat,
    List<Map<String, String>>? tafsirBooks,
    List<Map<String, String>>? khatamPlans,
  }) {
    return ContentState(
      loaded: loaded ?? this.loaded,
      announcements: announcements ?? this.announcements,
      hadiths: hadiths ?? this.hadiths,
      azkar: azkar ?? this.azkar,
      books: books ?? this.books,
      lectures: lectures ?? this.lectures,
      podcasts: podcasts ?? this.podcasts,
      radio: radio ?? this.radio,
      stories: stories ?? this.stories,
      videos: videos ?? this.videos,
      contactLinks: contactLinks ?? this.contactLinks,
      hadithCategories: hadithCategories ?? this.hadithCategories,
      hadithLibrary: hadithLibrary ?? this.hadithLibrary,
      azkarCategories: azkarCategories ?? this.azkarCategories,
      azkarLibrary: azkarLibrary ?? this.azkarLibrary,
      duas: duas ?? this.duas,
      asmaAllah: asmaAllah ?? this.asmaAllah,
      muhasaba: muhasaba ?? this.muhasaba,
      zakat: zakat ?? this.zakat,
      cities: cities ?? this.cities,
      reciters: reciters ?? this.reciters,
      qiraat: qiraat ?? this.qiraat,
      tafsirBooks: tafsirBooks ?? this.tafsirBooks,
      khatamPlans: khatamPlans ?? this.khatamPlans,
    );
  }
}

class ContentNotifier extends StateNotifier<ContentState> {
  final SyncClient? _sync;
  final bool Function()? _canManage;

  ContentNotifier({SyncClient? sync, bool Function()? canManage})
      : _sync = sync,
        _canManage = canManage,
        super(const ContentState()) {
    _load();
  }

  /// Content mutations (text, images, links, lists) are only allowed for the
  /// admin or accounts holding the `manage_content` permission. Remote content
  /// received from the sync server bypasses this check.
  void _ensureCanManage() {
    if (_canManage != null && !_canManage!()) {
      throw const AuthException(
        'ليست لديك صلاحية تعديل المحتوى. تواصل مع المشرف لمنحك صلاحية إدارة المحتوى.',
      );
    }
  }

  static const List<String> libraryCollections = [
    'books',
    'lectures',
    'podcasts',
    'radio',
    'stories',
    'videos',
    'contactLinks',
    'hadithCategories',
    'hadithLibrary',
    'azkarCategories',
    'azkarLibrary',
    'duas',
    'asmaAllah',
    'muhasaba',
    'zakat',
    'cities',
    'reciters',
    'qiraat',
    'tafsirBooks',
    'khatamPlans',
  ];

  static const String _announcementsKey = 'siraaj_content_announcements_v1';
  static const String _hadithsKey = 'siraaj_content_hadiths_v1';
  static const String _azkarKey = 'siraaj_content_azkar_v1';
  static const Map<String, String> _libraryKeys = {
    'books': 'siraaj_content_books_v1',
    'lectures': 'siraaj_content_lectures_v1',
    'podcasts': 'siraaj_content_podcasts_v1',
    'radio': 'siraaj_content_radio_v1',
    'stories': 'siraaj_content_stories_v1',
    'videos': 'siraaj_content_videos_v1',
    'contactLinks': 'siraaj_content_contact_links_v1',
    'hadithCategories': 'siraaj_content_hadith_categories_v1',
    'hadithLibrary': 'siraaj_content_hadith_library_v1',
    'azkarCategories': 'siraaj_content_azkar_categories_v1',
    'azkarLibrary': 'siraaj_content_azkar_library_v1',
    'duas': 'siraaj_content_duas_v1',
    'asmaAllah': 'siraaj_content_asma_allah_v1',
    'muhasaba': 'siraaj_content_muhasaba_v1',
    'zakat': 'siraaj_content_zakat_v1',
    'cities': 'siraaj_content_cities_v1',
    'reciters': 'siraaj_content_reciters_v1',
    'qiraat': 'siraaj_content_qiraat_v1',
    'tafsirBooks': 'siraaj_content_tafsir_books_v1',
    'khatamPlans': 'siraaj_content_khatam_plans_v1',
  };

  static List<Map<String, String>> Function() _defaultsFor(String key) {
    switch (key) {
      case 'books':
        return BookData.defaultMaps;
      case 'lectures':
        return LectureData.defaultMaps;
      case 'podcasts':
        return PodcastData.defaultMaps;
      case 'radio':
        return RadioData.defaultMaps;
      case 'stories':
        return StoriesData.defaultMaps;
      case 'videos':
        return VideoData.defaultMaps;
      case 'contactLinks':
        return ContactLinkData.defaultMaps;
      case 'hadithCategories':
        return hadithDefaultCategoryMaps;
      case 'hadithLibrary':
        return hadithDefaultLibraryMaps;
      case 'azkarCategories':
        return azkarDefaultCategoryMaps;
      case 'azkarLibrary':
        return azkarDefaultLibraryMaps;
      case 'duas':
        return duaDefaultMaps;
      case 'asmaAllah':
        return asmaAllahDefaultMaps;
      case 'muhasaba':
        return muhasabaDefaultMaps;
      case 'zakat':
        return zakatDefaultMaps;
      case 'cities':
        return citiesDefaultMaps;
      case 'reciters':
        return recitersDefaultMaps;
      case 'qiraat':
        return qiraatDefaultMaps;
      case 'tafsirBooks':
        return tafsirDefaultMaps;
      case 'khatamPlans':
        return quranTrackerDefaultPlanMaps;
      default:
        return () => const [];
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();

    Future<List<Map<String, String>>> loadOrSeed(String key) async {
      final prefsKey = _libraryKeys[key]!;
      if (prefs.containsKey(prefsKey)) {
        return _decode(prefs.getString(prefsKey));
      }
      final seeded = _defaultsFor(key)();
      await prefs.setString(prefsKey, jsonEncode(seeded));
      return seeded;
    }

    final loaded = <String, List<Map<String, String>>>{};
    for (final collection in libraryCollections) {
      loaded[collection] = await loadOrSeed(collection);
    }

    if (!mounted) return;
    state = ContentState(
      loaded: true,
      announcements: _decode(prefs.getString(_announcementsKey)),
      hadiths: _decode(prefs.getString(_hadithsKey)),
      azkar: _decode(prefs.getString(_azkarKey)),
      books: loaded['books']!,
      lectures: loaded['lectures']!,
      podcasts: loaded['podcasts']!,
      radio: loaded['radio']!,
      stories: loaded['stories']!,
      videos: loaded['videos']!,
      contactLinks: loaded['contactLinks']!,
      hadithCategories: loaded['hadithCategories']!,
      hadithLibrary: loaded['hadithLibrary']!,
      azkarCategories: loaded['azkarCategories']!,
      azkarLibrary: loaded['azkarLibrary']!,
      duas: loaded['duas']!,
      asmaAllah: loaded['asmaAllah']!,
      muhasaba: loaded['muhasaba']!,
      zakat: loaded['zakat']!,
      cities: loaded['cities']!,
      reciters: loaded['reciters']!,
      qiraat: loaded['qiraat']!,
      tafsirBooks: loaded['tafsirBooks']!,
      khatamPlans: loaded['khatamPlans']!,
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

  String _prefixFor(String collection) {
    switch (collection) {
      case 'announcements':
        return 'ann';
      case 'hadiths':
        return 'hadith';
      case 'azkar':
        return 'zikr';
      case 'books':
        return 'book';
      case 'lectures':
        return 'lecture';
      case 'podcasts':
        return 'podcast';
      case 'radio':
        return 'radio';
      case 'stories':
        return 'story';
      case 'videos':
        return 'video';
      case 'contactLinks':
        return 'link';
      case 'hadithCategories':
        return 'hcat';
      case 'hadithLibrary':
        return 'hlib';
      case 'azkarCategories':
        return 'zcat';
      case 'azkarLibrary':
        return 'zlib';
      case 'duas':
        return 'dua';
      case 'asmaAllah':
        return 'asma';
      case 'muhasaba':
        return 'muh';
      case 'zakat':
        return 'zakat';
      case 'cities':
        return 'city';
      case 'reciters':
        return 'reciter';
      case 'qiraat':
        return 'qiraah';
      case 'tafsirBooks':
        return 'tafsir';
      case 'khatamPlans':
        return 'plan';
      default:
        return 'item';
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_announcementsKey, jsonEncode(state.announcements));
    await prefs.setString(_hadithsKey, jsonEncode(state.hadiths));
    await prefs.setString(_azkarKey, jsonEncode(state.azkar));
    for (final collection in libraryCollections) {
      await prefs.setString(
        _libraryKeys[collection]!,
        jsonEncode(state.itemsFor(collection)),
      );
    }
  }

  String _signature(ContentState value) => jsonEncode({
        'a': value.announcements,
        'h': value.hadiths,
        'z': value.azkar,
        for (final collection in libraryCollections)
          collection: value.itemsFor(collection),
      });

  /// Applies content received from the sync server without re-enqueueing it.
  /// Library collections passed as `null` are not present on the server yet
  /// (old server state) so the device keeps its local defaults until the admin
  /// changes them.
  Future<void> applyRemoteContent({
    required List<Map<String, String>> announcements,
    required List<Map<String, String>> hadiths,
    required List<Map<String, String>> azkar,
    List<Map<String, String>>? books,
    List<Map<String, String>>? lectures,
    List<Map<String, String>>? podcasts,
    List<Map<String, String>>? radio,
    List<Map<String, String>>? stories,
    List<Map<String, String>>? videos,
    List<Map<String, String>>? contactLinks,
    List<Map<String, String>>? hadithCategories,
    List<Map<String, String>>? hadithLibrary,
    List<Map<String, String>>? azkarCategories,
    List<Map<String, String>>? azkarLibrary,
    List<Map<String, String>>? duas,
    List<Map<String, String>>? asmaAllah,
    List<Map<String, String>>? muhasaba,
    List<Map<String, String>>? zakat,
    List<Map<String, String>>? cities,
    List<Map<String, String>>? reciters,
    List<Map<String, String>>? qiraat,
    List<Map<String, String>>? tafsirBooks,
    List<Map<String, String>>? khatamPlans,
  }) async {
    final next = state.copyWith(
      announcements: announcements,
      hadiths: hadiths,
      azkar: azkar,
      books: books ?? state.books,
      lectures: lectures ?? state.lectures,
      podcasts: podcasts ?? state.podcasts,
      radio: radio ?? state.radio,
      stories: stories ?? state.stories,
      videos: videos ?? state.videos,
      contactLinks: contactLinks ?? state.contactLinks,
      hadithCategories: hadithCategories ?? state.hadithCategories,
      hadithLibrary: hadithLibrary ?? state.hadithLibrary,
      azkarCategories: azkarCategories ?? state.azkarCategories,
      azkarLibrary: azkarLibrary ?? state.azkarLibrary,
      duas: duas ?? state.duas,
      asmaAllah: asmaAllah ?? state.asmaAllah,
      muhasaba: muhasaba ?? state.muhasaba,
      zakat: zakat ?? state.zakat,
      cities: cities ?? state.cities,
      reciters: reciters ?? state.reciters,
      qiraat: qiraat ?? state.qiraat,
      tafsirBooks: tafsirBooks ?? state.tafsirBooks,
      khatamPlans: khatamPlans ?? state.khatamPlans,
    );
    if (_signature(state) == _signature(next)) return;
    if (!mounted) return;
    state = next;
    await _persist();
  }

  Future<void> _enqueue(
    String collection,
    String op,
    String id,
    Map<String, dynamic>? data,
  ) async {
    await _sync?.enqueue(
      collection: collection,
      op: op,
      id: id,
      data: data,
    );
  }

  Future<void> _setItems(
    String collection,
    List<Map<String, String>> items,
  ) async {
    switch (collection) {
      case 'announcements':
        state = state.copyWith(announcements: items);
        break;
      case 'hadiths':
        state = state.copyWith(hadiths: items);
        break;
      case 'azkar':
        state = state.copyWith(azkar: items);
        break;
      case 'books':
        state = state.copyWith(books: items);
        break;
      case 'lectures':
        state = state.copyWith(lectures: items);
        break;
      case 'podcasts':
        state = state.copyWith(podcasts: items);
        break;
      case 'radio':
        state = state.copyWith(radio: items);
        break;
      case 'stories':
        state = state.copyWith(stories: items);
        break;
      case 'videos':
        state = state.copyWith(videos: items);
        break;
      case 'contactLinks':
        state = state.copyWith(contactLinks: items);
        break;
      case 'hadithCategories':
        state = state.copyWith(hadithCategories: items);
        break;
      case 'hadithLibrary':
        state = state.copyWith(hadithLibrary: items);
        break;
      case 'azkarCategories':
        state = state.copyWith(azkarCategories: items);
        break;
      case 'azkarLibrary':
        state = state.copyWith(azkarLibrary: items);
        break;
      case 'duas':
        state = state.copyWith(duas: items);
        break;
      case 'asmaAllah':
        state = state.copyWith(asmaAllah: items);
        break;
      case 'muhasaba':
        state = state.copyWith(muhasaba: items);
        break;
      case 'zakat':
        state = state.copyWith(zakat: items);
        break;
      case 'cities':
        state = state.copyWith(cities: items);
        break;
      case 'reciters':
        state = state.copyWith(reciters: items);
        break;
      case 'qiraat':
        state = state.copyWith(qiraat: items);
        break;
      case 'tafsirBooks':
        state = state.copyWith(tafsirBooks: items);
        break;
      case 'khatamPlans':
        state = state.copyWith(khatamPlans: items);
        break;
      default:
        return;
    }
    await _persist();
  }

  Future<void> _upsertItem(String collection, Map<String, String> item) async {
    _ensureCanManage();
    final items = [...state.itemsFor(collection)];
    final id = item['id'] ?? '';
    final index = items.indexWhere((e) => e['id'] == id);
    if (index >= 0) {
      items[index] = item;
    } else {
      items.add(item);
    }
    await _setItems(collection, items);
    await _enqueue(collection, 'upsert', id, item);
  }

  Future<void> _deleteItem(String collection, String id) async {
    _ensureCanManage();
    final items =
        state.itemsFor(collection).where((e) => e['id'] != id).toList();
    await _setItems(collection, items);
    await _enqueue(collection, 'delete', id, null);
  }

  /// Library collections are pushed as a full replacement snapshot so that
  /// edits/deletions also work on servers that still hold an older state file
  /// without these collections, and every device receives the exact list.
  Future<void> _replaceLibrary(
    String collection,
    List<Map<String, String>> items,
  ) async {
    _ensureCanManage();
    await _setItems(collection, items);
    await _enqueue(collection, 'replace', collection, {'items': items});
  }

  /// Generic save used by the admin dashboard for all library collections.
  Future<void> saveItem(String collection, Map<String, String> data) async {
    final item = Map<String, String>.from(data);
    var id = (item['id'] ?? '').trim();
    if (id.isEmpty) {
      id = '${_prefixFor(collection)}_${_newId()}';
    }
    item['id'] = id;
    if (libraryCollections.contains(collection)) {
      final items = [...state.itemsFor(collection)];
      final index = items.indexWhere((e) => e['id'] == id);
      if (index >= 0) {
        items[index] = item;
      } else {
        items.add(item);
      }
      await _replaceLibrary(collection, items);
      return;
    }
    await _upsertItem(collection, item);
  }

  /// Generic delete used by the admin dashboard.
  Future<void> deleteItem(String collection, String id) async {
    if (id.trim().isEmpty) return;
    if (libraryCollections.contains(collection)) {
      final items =
          state.itemsFor(collection).where((e) => e['id'] != id).toList();
      await _replaceLibrary(collection, items);
      return;
    }
    await _deleteItem(collection, id);
  }

  Future<void> addAnnouncement({
    required String title,
    required String body,
    String emoji = '📣',
  }) async {
    final item = {
      'id': _newId(),
      'emoji': emoji.trim().isEmpty ? '📣' : emoji.trim(),
      'title': title.trim(),
      'body': body.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _upsertItem('announcements', item);
  }

  Future<void> updateAnnouncement(
    String id, {
    required String title,
    required String body,
    String emoji = '📣',
  }) async {
    final existing = state.announcements
        .where((e) => e['id'] == id)
        .cast<Map<String, String>?>()
        .firstWhere((e) => true, orElse: () => null);
    final item = <String, String>{
      ...?existing,
      'id': id,
      'emoji': emoji.trim().isEmpty ? '📣' : emoji.trim(),
      'title': title.trim(),
      'body': body.trim(),
      'createdAt':
          existing?['createdAt'] ?? DateTime.now().toIso8601String(),
    };
    await _upsertItem('announcements', item);
  }

  Future<void> deleteAnnouncement(String id) =>
      _deleteItem('announcements', id);

  Future<void> addHadith({
    required String title,
    required String text,
    required String narrator,
    required String source,
  }) async {
    final item = {
      'id': _newId(),
      'title': title.trim(),
      'text': text.trim(),
      'narrator': narrator.trim(),
      'source': source.trim().isEmpty ? 'متفق عليه' : source.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _upsertItem('hadiths', item);
  }

  Future<void> updateHadith(
    String id, {
    required String title,
    required String text,
    required String narrator,
    required String source,
  }) async {
    final existing = state.hadiths
        .where((e) => e['id'] == id)
        .cast<Map<String, String>?>()
        .firstWhere((e) => true, orElse: () => null);
    final item = <String, String>{
      ...?existing,
      'id': id,
      'title': title.trim(),
      'text': text.trim(),
      'narrator': narrator.trim(),
      'source': source.trim().isEmpty ? 'متفق عليه' : source.trim(),
      'createdAt':
          existing?['createdAt'] ?? DateTime.now().toIso8601String(),
    };
    await _upsertItem('hadiths', item);
  }

  Future<void> deleteHadith(String id) => _deleteItem('hadiths', id);

  Future<void> addZikr({
    required String title,
    required String arabic,
    required String count,
    required String virtue,
  }) async {
    final item = {
      'id': _newId(),
      'text': title.trim(),
      'arabic': arabic.trim(),
      'count': (int.tryParse(count.trim()) ?? 1).clamp(1, 1000).toString(),
      'virtue': virtue.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _upsertItem('azkar', item);
  }

  Future<void> updateZikr(
    String id, {
    required String title,
    required String arabic,
    required String count,
    required String virtue,
  }) async {
    final existing = state.azkar
        .where((e) => e['id'] == id)
        .cast<Map<String, String>?>()
        .firstWhere((e) => true, orElse: () => null);
    final item = <String, String>{
      ...?existing,
      'id': id,
      'text': title.trim(),
      'arabic': arabic.trim(),
      'count':
          (int.tryParse(count.trim()) ?? 1).clamp(1, 1000).toString(),
      'virtue': virtue.trim(),
      'createdAt':
          existing?['createdAt'] ?? DateTime.now().toIso8601String(),
    };
    await _upsertItem('azkar', item);
  }

  Future<void> deleteZikr(String id) => _deleteItem('azkar', id);
}

final contentProvider =
    StateNotifierProvider<ContentNotifier, ContentState>((ref) {
  return ContentNotifier(
    sync: ref.read(syncClientProvider),
    canManage: () => ref.read(authProvider).can(Permissions.manageContent),
  );
});

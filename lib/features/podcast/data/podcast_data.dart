enum MediaType { audio, video, link }

class PodcastEpisode {
  final String id;
  final String title;
  final String speaker;
  final String description;
  final String mediaUrl;
  final String duration;
  final String category;
  final String imageUrl;
  final DateTime date;
  final MediaType type;

  const PodcastEpisode({
    required this.id,
    required this.title,
    required this.speaker,
    required this.description,
    required this.mediaUrl,
    required this.duration,
    required this.category,
    required this.imageUrl,
    required this.date,
    this.type = MediaType.audio,
  });
}

/// Offline podcast / recitation library. All audio files are bundled inside
/// the app (`assets/audio/surahs/`) so playback works with no internet.
class PodcastData {
  static const List<Map<String, String>> _surahs = [
    {'n': '1', 'name': 'الفاتحة', 'duration': '01:30'},
    {'n': '112', 'name': 'الإخلاص', 'duration': '00:45'},
    {'n': '113', 'name': 'الفلق', 'duration': '00:50'},
    {'n': '114', 'name': 'الناس', 'duration': '01:00'},
    {'n': '108', 'name': 'الكوثر', 'duration': '00:30'},
    {'n': '103', 'name': 'العصر', 'duration': '00:25'},
    {'n': '110', 'name': 'النصر', 'duration': '00:40'},
    {'n': '109', 'name': 'الكافرون', 'duration': '01:05'},
  ];

  static final List<PodcastEpisode> episodes = List.generate(_surahs.length, (i) {
    final s = _surahs[i];
    return PodcastEpisode(
      id: '${i + 1}',
      title: 'سورة ${s['name']} — مشاري راشد العفاسي',
      speaker: 'مشاري راشد العفاسي',
      description: 'تلاوة كاملة محفوظة داخل التطبيق لسورة ${s['name']} تعمل بدون إنترنت.',
      mediaUrl: 'audio/surahs/${s['n']}.mp3',
      duration: s['duration']!,
      category: 'تلاوات محفوظة',
      imageUrl: '',
      date: DateTime(2026, 1, 1 + i),
      type: MediaType.audio,
    );
  });

  static List<String> getCategories() {
    return episodes.map((e) => e.category).toSet().toList();
  }

  static List<PodcastEpisode> getEpisodesByCategory(String category) {
    if (category == 'الكل') return episodes;
    return episodes.where((e) => e.category == category).toList();
  }
}

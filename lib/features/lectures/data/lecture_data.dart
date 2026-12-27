enum MediaType { audio, video, link }

class Lecture {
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

  const Lecture({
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

  Map<String, String> toMap() => {
        'id': id,
        'title': title,
        'speaker': speaker,
        'description': description,
        'mediaUrl': mediaUrl,
        'duration': duration,
        'category': category,
        'imageUrl': imageUrl,
        'date': date.toIso8601String(),
        'type': type.name,
      };

  factory Lecture.fromMap(Map<String, String> map) => Lecture(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        speaker: map['speaker'] ?? '',
        description: map['description'] ?? '',
        mediaUrl: map['mediaUrl'] ?? '',
        duration: map['duration'] ?? '',
        category: (map['category'] ?? '').trim().isEmpty
            ? 'عام'
            : map['category']!.trim(),
        imageUrl: map['imageUrl'] ?? '',
        date: DateTime.tryParse(map['date'] ?? '') ?? DateTime(2026),
        type: _mediaTypeFromString(map['type']),
      );
}

MediaType _mediaTypeFromString(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'video':
    case 'فيديو':
      return MediaType.video;
    case 'link':
    case 'رابط':
      return MediaType.link;
    default:
      return MediaType.audio;
  }
}

/// Offline lessons & recitations library. All audio is bundled in the app.
class LectureData {
  static const List<Map<String, String>> _surahs = [
    {'n': '1', 'name': 'الفاتحة', 'duration': '01:30', 'category': 'تلاوات'},
    {'n': '112', 'name': 'الإخلاص', 'duration': '00:45', 'category': 'تلاوات'},
    {'n': '113', 'name': 'الفلق', 'duration': '00:50', 'category': 'تلاوات'},
    {'n': '114', 'name': 'الناس', 'duration': '01:00', 'category': 'تلاوات'},
    {'n': '108', 'name': 'الكوثر', 'duration': '00:30', 'category': 'تلاوات'},
    {'n': '103', 'name': 'العصر', 'duration': '00:25', 'category': 'تلاوات'},
    {'n': '110', 'name': 'النصر', 'duration': '00:40', 'category': 'تلاوات'},
    {'n': '109', 'name': 'الكافرون', 'duration': '01:05', 'category': 'تلاوات'},
  ];

  static final List<Lecture> lectures = List.generate(_surahs.length, (i) {
    final s = _surahs[i];
    return Lecture(
      id: '${i + 1}',
      title: 'تلاوة سورة ${s['name']} — مشاري راشد العفاسي',
      speaker: 'مشاري راشد العفاسي',
      description: 'تلاوة كاملة محفوظة داخل التطبيق تعمل بدون إنترنت.',
      mediaUrl: 'audio/surahs/${s['n']}.mp3',
      duration: s['duration']!,
      category: s['category']!,
      imageUrl: '',
      date: DateTime(2026, 1, 1 + i),
      type: MediaType.audio,
    );
  });

  static List<Map<String, String>> defaultMaps() =>
      lectures.map((e) => e.toMap()).toList(growable: false);

  static List<String> getCategories() {
    return lectures.map((e) => e.category).toSet().toList();
  }

  static List<Lecture> getLecturesByCategory(String category) {
    if (category == 'الكل') return lectures;
    return lectures.where((e) => e.category == category).toList();
  }
}

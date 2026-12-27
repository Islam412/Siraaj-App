/// A video/link item managed from the admin dashboard and synced to every
/// device. Videos are opened externally with `url_launcher`, so the app stays
/// fully usable offline (the list and metadata are cached locally).
class VideoItem {
  final String id;
  final String title;
  final String description;
  final String url;
  final String thumbnailUrl;
  final String category;
  final String duration;
  final String speaker;

  const VideoItem({
    required this.id,
    required this.title,
    required this.description,
    required this.url,
    this.thumbnailUrl = '',
    this.category = 'عام',
    this.duration = '',
    this.speaker = '',
  });

  Map<String, String> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'url': url,
        'thumbnailUrl': thumbnailUrl,
        'category': category,
        'duration': duration,
        'speaker': speaker,
      };

  factory VideoItem.fromMap(Map<String, String> map) => VideoItem(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        description: map['description'] ?? '',
        url: map['url'] ?? '',
        thumbnailUrl: map['thumbnailUrl'] ?? '',
        category: (map['category'] ?? '').trim().isEmpty
            ? 'عام'
            : map['category']!.trim(),
        duration: map['duration'] ?? '',
        speaker: map['speaker'] ?? '',
      );
}

class VideoData {
  /// Videos are added by the admin from the dashboard; the default list is
  /// intentionally empty (no fabricated religious content).
  static const List<VideoItem> defaultVideos = [];

  static List<Map<String, String>> defaultMaps() =>
      defaultVideos.map((v) => v.toMap()).toList(growable: false);
}

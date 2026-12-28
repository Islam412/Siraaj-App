/// Resolves recitation audio for a given reciter, surah and ayah.
///
/// Every bundled reciter has offline per-ayah recordings for the short surahs
/// shipped inside the app (`assets/audio/reciters/`). Reciters edited from the
/// admin dashboard can optionally provide an `audioUrl` template containing
/// `{surah}` (3 digits), `{ayah}` (3 digits) or `{surahPlain}` / `{ayahPlain}`.
class ReciterAudio {
  ReciterAudio._();

  /// Short surahs bundled offline for every reciter.
  static const Set<int> shortSurahs = {
    1,
    103,
    108,
    109,
    110,
    112,
    113,
    114,
  };

  /// Surahs bundled offline for every reciter.
  static const Set<int> bundledSurahs = shortSurahs;

  /// Reciter ids with bundled offline recordings (all short surahs).
  static const Set<String> bundledReciterIds = {
    'ar.alafasy',
    'ar.abdurrahmaansudais',
    'ar.saoodshuraym',
    'ar.mahermuaiqly',
    'ar.abdullahbasfar',
    'ar.husary',
    'ar.husarymujawwad',
    'ar.minshawi',
    'ar.minshawimujawwad',
    'ar.abdulbasitmurattal',
    'ar.abdulbasitmujawwad',
    'ar.muhammadayyoub',
    'ar.muhammadjibreel',
    'ar.ibrahimakhdar',
    'ar.hanirifai',
    'ar.ahmadajamy',
    'ar.shaatree',
    'ar.aliabdurrahman',
    'ar.yasserdossari',
  };

  /// Offline surahs available for a reciter (empty for unknown reciters).
  static Set<int> surahsFor(String reciterId) {
    return bundledReciterIds.contains(reciterId) ? shortSurahs : const {};
  }

  static String safeId(String id) {
    // Reciter ids use dots (e.g. `ar.alafasy`); keep them in asset names while
    // stripping path separators and any other unsafe characters.
    return id.trim().replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  }

  static String _pad3(int value) => value.toString().padLeft(3, '0');

  /// Whether offline audio exists for [reciterId] in [surahNumber].
  static bool hasOfflineSurah(String reciterId, int surahNumber) {
    return surahsFor(reciterId).contains(surahNumber);
  }

  /// Asset path (relative to `assets/`) for a bundled per-ayah recording.
  static String? assetPath(String reciterId, int surahNumber, int ayahNumber) {
    if (!hasOfflineSurah(reciterId, surahNumber)) return null;
    if (ayahNumber < 1) return null;
    return 'audio/reciters/${safeId(reciterId)}_${_pad3(surahNumber)}${_pad3(ayahNumber)}.mp3';
  }

  /// All bundled per-ayah asset paths for a surah, starting at [fromAyah].
  static List<String> ayahAssetPaths(
    String reciterId,
    int surahNumber,
    int ayahCount, {
    int fromAyah = 1,
  }) {
    if (!hasOfflineSurah(reciterId, surahNumber)) return const [];
    if (fromAyah > ayahCount) return const [];
    final paths = <String>[];
    for (var ayah = fromAyah < 1 ? 1 : fromAyah; ayah <= ayahCount; ayah++) {
      final path = assetPath(reciterId, surahNumber, ayah);
      if (path != null) paths.add(path);
    }
    return paths;
  }

  /// Builds a playable URL from the admin-editable `audioUrl` field.
  static String? resolveAudioUrl(
    String? templateTemplate, {
    required int surahNumber,
    required int ayahNumber,
  }) {
    final template = (templateTemplate ?? '').trim();
    if (template.isEmpty) return null;
    var result = template
        .replaceAll('{surah}', _pad3(surahNumber))
        .replaceAll('{ayah}', _pad3(ayahNumber))
        .replaceAll('{surahPlain}', '$surahNumber')
        .replaceAll('{ayahPlain}', '$ayahNumber');
    if (result == template) {
      // No placeholders: if it is a directory base, append the ayah file name.
      final lastSegment = result.split('/').last;
      if (!lastSegment.contains('.')) {
        if (!result.endsWith('/')) result = '$result/';
        result = '$result${_pad3(surahNumber)}${_pad3(ayahNumber)}.mp3';
      }
    }
    return result;
  }

  /// True when the admin `audioUrl` template can serve per-ayah playback.
  static bool isRemoteTemplate(String? template) {
    final value = (template ?? '').trim();
    return value.startsWith('http://') || value.startsWith('https://');
  }
}

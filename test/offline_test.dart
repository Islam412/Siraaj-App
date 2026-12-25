import 'package:flutter_test/flutter_test.dart';

import 'package:siraaj/core/offline/offline_quran_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('offline Quran data contains all 114 surahs and tafsir', () async {
    final surahs = await OfflineQuranService.surahList();
    expect(surahs.length, 114);
    expect(surahs.first['number'], 1);
    expect(surahs.first['numberOfAyahs'], 7);
    expect((surahs.last['numberOfAyahs'] as int) > 0, isTrue);

    final fatiha = await OfflineQuranService.ayahs(1);
    expect(fatiha.length, 7);
    expect('${fatiha.first['text']}'.contains('بِسْمِ'), isTrue);

    final tafsir = await OfflineQuranService.tafsirFor(1, 1);
    expect(tafsir.trim().isNotEmpty, isTrue);
    expect(tafsir, isNot('التفسير غير متوفر لهذه الآية'));
  });

  test('bundled offline audio assets are mapped for short surahs', () {
    expect(OfflineQuranService.audioAssetFor(1, 1), 'audio/quran/1.mp3');
    expect(OfflineQuranService.audioAssetFor(112, 1), 'audio/quran/6222.mp3');
    expect(OfflineQuranService.audioAssetFor(114, 6), 'audio/quran/6236.mp3');
    expect(OfflineQuranService.audioAssetFor(2, 1), isNull);
    expect(OfflineQuranService.surahAudioAsset(1), 'audio/surahs/1.mp3');
    expect(OfflineQuranService.surahAudioAsset(112), 'audio/surahs/112.mp3');
    expect(OfflineQuranService.surahAudioAsset(18), isNull);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:siraaj/features/quran/data/reciter_audio.dart';
import 'package:siraaj/features/quran/data/reciters_data.dart';

void main() {
  group('ReciterAudio', () {
    test('every bundled reciter has the offline short-surah assets', () {
      expect(RecitersData.reciters, isNotEmpty);
      for (final reciter in RecitersData.reciters) {
        expect(
          ReciterAudio.bundledReciterIds,
          contains(reciter.id),
          reason: '${reciter.name} (${reciter.id}) missing bundled audio',
        );
        for (final surah in ReciterAudio.shortSurahs) {
          expect(
            ReciterAudio.hasOfflineSurah(reciter.id, surah),
            isTrue,
            reason: '${reciter.name} missing surah $surah',
          );
        }
        expect(ReciterAudio.hasOfflineSurah(reciter.id, 2), isFalse);
        expect(
          ReciterAudio.surahsFor(reciter.id),
          containsAll(ReciterAudio.shortSurahs),
        );
      }
      expect(ReciterAudio.hasOfflineSurah('unknown_reciter', 1), isFalse);
    });

    test('reciter assets contain distinct audio content', () {
      final first = File('assets/audio/reciters/ar.alafasy_112001.mp3');
      final second = File('assets/audio/reciters/ar.husary_112001.mp3');
      expect(first.existsSync(), isTrue);
      expect(second.existsSync(), isTrue);
      expect(
        first.readAsBytesSync(),
        isNot(equals(second.readAsBytesSync())),
      );
    });

    test('asset paths are unique per reciter and formatted with 3 digits', () {
      final first = ReciterAudio.assetPath('ar.alafasy', 1, 7);
      final second = ReciterAudio.assetPath('ar.husary', 1, 7);
      expect(first, 'audio/reciters/ar.alafasy_001007.mp3');
      expect(second, 'audio/reciters/ar.husary_001007.mp3');
      expect(first, isNot(second));
      expect(ReciterAudio.assetPath('ar.alafasy', 1, 0), isNull);
      expect(ReciterAudio.assetPath('ar.alafasy', 2, 1), isNull);
    });

    test('ayahAssetPaths lists the requested range in order', () {
      final paths = ReciterAudio.ayahAssetPaths(
        'ar.alafasy',
        1,
        7,
        fromAyah: 3,
      );
      expect(paths, [
        'audio/reciters/ar.alafasy_001003.mp3',
        'audio/reciters/ar.alafasy_001004.mp3',
        'audio/reciters/ar.alafasy_001005.mp3',
        'audio/reciters/ar.alafasy_001006.mp3',
        'audio/reciters/ar.alafasy_001007.mp3',
      ]);
      expect(
        ReciterAudio.ayahAssetPaths('ar.alafasy', 1, 7, fromAyah: 99),
        isEmpty,
      );
    });

    test('admin audioUrl templates resolve with placeholders or directory', () {
      expect(
        ReciterAudio.resolveAudioUrl(
          'https://example.com/quran/{surah}{ayah}.mp3',
          surahNumber: 1,
          ayahNumber: 2,
        ),
        'https://example.com/quran/001002.mp3',
      );
      expect(
        ReciterAudio.resolveAudioUrl(
          'https://example.com/quran/{surahPlain}/{ayahPlain}.mp3',
          surahNumber: 36,
          ayahNumber: 5,
        ),
        'https://example.com/quran/36/5.mp3',
      );
      expect(
        ReciterAudio.resolveAudioUrl(
          'https://example.com/quran/reciter/',
          surahNumber: 112,
          ayahNumber: 1,
        ),
        'https://example.com/quran/reciter/112001.mp3',
      );
      expect(
        ReciterAudio.resolveAudioUrl(
          'https://example.com/quran/001.mp3',
          surahNumber: 1,
          ayahNumber: 1,
        ),
        'https://example.com/quran/001.mp3',
      );
      expect(
        ReciterAudio.resolveAudioUrl(
          '   ',
          surahNumber: 1,
          ayahNumber: 1,
        ),
        isNull,
      );
      expect(
        ReciterAudio.isRemoteTemplate('https://example.com/a.mp3'),
        isTrue,
      );
      expect(
        ReciterAudio.isRemoteTemplate('audio/reciters/x.mp3'),
        isFalse,
      );
    });

    test('all declared offline reciter assets exist on disk (per-ayah)', () {
      const surahAyahCounts = {
        1: 7,
        103: 3,
        108: 3,
        109: 6,
        110: 3,
        112: 4,
        113: 5,
        114: 6,
      };
      var checked = 0;
      for (final reciterId in ReciterAudio.bundledReciterIds) {
        for (final entry in surahAyahCounts.entries) {
          for (var ayah = 1; ayah <= entry.value; ayah++) {
            final path = ReciterAudio.assetPath(reciterId, entry.key, ayah);
            expect(path, isNotNull);
            final file = File('assets/$path');
            expect(
              file.existsSync(),
              isTrue,
              reason: 'Missing asset for $reciterId ${entry.key}:$ayah',
            );
            expect(file.lengthSync(), greaterThan(1000));
            checked++;
          }
        }
      }
      expect(checked, 703);
    });
  });
}

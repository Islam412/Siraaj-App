import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../models/reminder_models.dart';

/// Persists and plays the short tick sound used while counting tasbih/azkar.
class CounterSoundStore {
  static const String prefsKey = 'siraaj_counter_sound_v1';
  static final AudioPlayer _player = AudioPlayer();

  static Future<CounterSound> load() async {
    final prefs = await SharedPreferences.getInstance();
    return CounterSound.byId(prefs.getString(prefsKey));
  }

  static Future<CounterSound> save(String id) async {
    final sound = CounterSound.byId(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, sound.id);
    return sound;
  }

  static Future<void> play(String id) async {
    final sound = CounterSound.byId(id);
    if (sound.asset.isEmpty) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(sound.asset.replaceFirst('assets/', '')));
    } catch (_) {
      // Sound playback must never block counting.
    }
  }
}

/// Shows a dialog allowing the user to choose the repetition/counter sound.
/// Returns the selected sound id (or null when dismissed).
Future<String?> showCounterSoundPicker(
  BuildContext context, {
  required String selectedId,
  bool allowNone = true,
}) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final surface = isDark ? AppColors.surface : Colors.white;
  final text = isDark ? Colors.white : AppColors.text;
  final muted = isDark ? Colors.white70 : AppColors.muted;
  final options = CounterSound.all
      .where((s) => allowNone || s.id != 'none')
      .toList();

  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(Icons.graphic_eq_rounded, color: AppColors.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'صوت التكرار والعدّ',
                style: AppText.amiri(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: text,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 360,
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                'اختر الصوت الذي تسمعه عند كل ضغطة على زر الذكر أو المسبحة.',
                style: AppText.amiri(fontSize: 12.5, color: muted, height: 1.5),
              ),
              const SizedBox(height: 10),
              ...options.map((sound) {
                final selected = sound.id == selectedId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      if (sound.asset.isNotEmpty) {
                        await CounterSoundStore.play(sound.id);
                      }
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext, sound.id);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.accent.withValues(alpha: 0.14)
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.04)
                                : AppColors.surfaceAlt),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? AppColors.accent
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : AppColors.border),
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            sound.asset.isEmpty
                                ? Icons.volume_off_rounded
                                : Icons.music_note_rounded,
                            size: 18,
                            color: selected ? AppColors.accent : muted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              sound.label,
                              style: AppText.amiri(
                                fontSize: 15,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: text,
                              ),
                            ),
                          ),
                          if (selected)
                            Icon(Icons.check_circle_rounded,
                                color: AppColors.accent, size: 20),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('إغلاق', style: AppText.amiri()),
          ),
        ],
      );
    },
  );
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../reminders/models/reminder_models.dart';
import '../../reminders/widgets/counter_sound_picker.dart';

class AzkarListWidget extends StatefulWidget {
  final dynamic category;
  final Function(int) onAllCompleted;

  const AzkarListWidget({
    super.key,
    required this.category,
    required this.onAllCompleted,
  });

  @override
  State<AzkarListWidget> createState() => _AzkarListWidgetState();
}

class _AzkarListWidgetState extends State<AzkarListWidget> {
  Map<int, int> _counts = {};
  String _counterSoundId = 'tick_soft';
  bool _isLoading = true;
  bool _allCompleted = false;

  String get _storageKey => 'azkar_counts_v2_${widget.category.name}';

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final prefs = await SharedPreferences.getInstance();
    final counterSound = await CounterSoundStore.load();
    final raw = prefs.getString(_storageKey);
    final loaded = <int, int>{};
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          final idx = int.tryParse(key);
          final count = int.tryParse('$value');
          if (idx != null && count != null && count > 0) loaded[idx] = count;
        });
      } catch (_) {
        // Ignore corrupted saved counts.
      }
    }
    if (!mounted) return;
    setState(() {
      _counts = loaded;
      _counterSoundId = counterSound.id;
      _allCompleted = _allDone(loaded);
      _isLoading = false;
    });
  }

  Future<void> _saveCounts() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        jsonEncode(_counts.map((key, value) => MapEntry('$key', value)));
    await prefs.setString(_storageKey, encoded);
  }

  bool _allDone([Map<int, int>? counts]) {
    final azkar = widget.category.azkar as List;
    final source = counts ?? _counts;
    for (int i = 0; i < azkar.length; i++) {
      final targetCount = azkar[i]['count'] as int;
      if ((source[i] ?? 0) < targetCount) return false;
    }
    return true;
  }

  void _incrementCount(int index) {
    setState(() {
      _counts[index] = (_counts[index] ?? 0) + 1;
    });
    _saveCounts();
    CounterSoundStore.play(_counterSoundId);
    _checkAllCompleted();
  }

  Future<void> _pickCounterSound() async {
    final picked = await showCounterSoundPicker(
      context,
      selectedId: _counterSoundId,
    );
    if (picked == null || !mounted) return;
    await CounterSoundStore.save(picked);
    if (!mounted) return;
    setState(() => _counterSoundId = picked);
    if (picked != 'none') {
      await CounterSoundStore.play(picked);
    }
  }

  void _resetCount(int index) {
    setState(() {
      _counts.remove(index);
      _allCompleted = false;
    });
    _saveCounts();
  }

  void _resetAllCounts() {
    setState(() {
      _counts.clear();
      _allCompleted = false;
    });
    _saveCounts();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم إعادة تعيين جميع الأذكار',
          style: AppText.amiri(fontSize: 16),
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _checkAllCompleted() {
    final allDone = _allDone();
    if (allDone && !_allCompleted) {
      setState(() => _allCompleted = true);
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _showCompletionDialog();
      });
    }
  }

  void _showCompletionDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.appBar : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.accent, size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'ما شاء الله!',
                style: AppText.amiri(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.text,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'لقد أكملت ${widget.category.name}\nبارك الله فيك',
          style: AppText.amiri(
            fontSize: 16,
            color: isDark ? Colors.white70 : AppColors.muted,
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetAllCounts();
              widget.onAllCompleted((widget.category.azkar as List).length);
            },
            child: Text(
              'إعادة تعيين والبدء من جديد',
              style: AppText.amiri(
                color: AppColors.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final azkar = widget.category.azkar as List;
    final hasAnyCount =
        azkar.asMap().entries.any((entry) => (_counts[entry.key] ?? 0) > 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                  compact ? 12 : 20, 8, compact ? 12 : 20, 0),
              child: Row(
                children: [
                  Icon(Icons.graphic_eq_rounded,
                      size: 18, color: AppColors.accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'صوت العدّ: ${CounterSound.byId(_counterSoundId).label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(fontSize: 12.5, color: muted),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _pickCounterSound,
                    icon: const Icon(Icons.music_note_rounded, size: 16),
                    label: Text('تغيير الصوت',
                        style: AppText.amiri(fontSize: 12.5)),
                  ),
                ],
              ),
            ),
            if (hasAnyCount)
              Padding(
                padding: EdgeInsets.fromLTRB(
                    compact ? 12 : 20, 12, compact ? 12 : 20, 4),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _resetAllCounts,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(
                      'إعادة تعيين جميع الأذكار',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(fontSize: 15),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  compact ? 12 : 20,
                  10,
                  compact ? 12 : 20,
                  28,
                ),
                itemCount: azkar.length,
                itemBuilder: (context, index) {
                  final zikr = azkar[index];
                  final currentCount = _counts[index] ?? 0;
                  final targetCount = zikr['count'] as int;
                  final isCompleted = currentCount >= targetCount;

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 7),
                    padding: EdgeInsets.all(compact ? 14 : 18),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Colors.green.withValues(alpha: isDark ? 0.18 : 0.10)
                          : cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isCompleted
                            ? Colors.green
                            : AppColors.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                zikr['text'] as String,
                                style: AppText.amiri(
                                  fontSize: compact ? 17 : 20,
                                  fontWeight: FontWeight.bold,
                                  color: isCompleted
                                      ? AppColors.success
                                      : textColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? Colors.green
                                    : AppColors.accent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$currentCount / $targetCount',
                                style: AppText.amiri(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          zikr['arabic'] as String,
                          style: AppText.amiri(
                            fontSize: compact ? 21 : 24,
                            color: textColor,
                            height: 2.0,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (zikr['virtue'] != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.accent
                                  .withValues(alpha: isDark ? 0.16 : 0.10),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(Icons.info_outline,
                                      color: AppColors.accent, size: 18),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    zikr['virtue'] as String,
                                    style: AppText.amiri(
                                      fontSize: 13.5,
                                      color: muted,
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isCompleted
                                    ? null
                                    : () => _incrementCount(index),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isCompleted
                                      ? Colors.green
                                      : AppColors.primary,
                                  disabledBackgroundColor: Colors.green,
                                  disabledForegroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  isCompleted ? '✓ تم الإكمال' : 'اضغط للذكر',
                                  style: AppText.amiri(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            if (currentCount > 0) ...[
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 46,
                                height: 46,
                                child: ElevatedButton(
                                  onPressed: () => _resetCount(index),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.warning,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Icon(Icons.refresh, size: 20),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

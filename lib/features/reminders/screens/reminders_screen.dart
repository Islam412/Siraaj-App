import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../core/responsive/responsive.dart';
import '../models/reminder_models.dart';
import '../providers/reminders_provider.dart';

class _ReminderPreset {
  final String label;
  final String text;
  final int intervalMinutes;
  final String soundId;

  const _ReminderPreset({
    required this.label,
    required this.text,
    required this.intervalMinutes,
    required this.soundId,
  });
}

const List<_ReminderPreset> _presets = [
  _ReminderPreset(
    label: 'اللهم صل على النبي ﷺ',
    text: 'اللهم صل وسلم على نبينا محمد ﷺ',
    intervalMinutes: 60,
    soundId: 'salawat_voice',
  ),
  _ReminderPreset(
    label: 'سبحان الله وبحمده',
    text: 'سبحان الله وبحمده، سبحان الله العظيم',
    intervalMinutes: 30,
    soundId: 'chime_golden',
  ),
  _ReminderPreset(
    label: 'أستغفر الله',
    text: 'أستغفر الله العظيم وأتوب إليه',
    intervalMinutes: 30,
    soundId: 'chime_soft',
  ),
  _ReminderPreset(
    label: 'لا حول ولا قوة إلا بالله',
    text: 'لا حول ولا قوة إلا بالله',
    intervalMinutes: 60,
    soundId: 'chime_warm',
  ),
];

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  final AudioPlayer _player = AudioPlayer();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _previewSound(String soundId) async {
    final sound = ReminderSound.byId(soundId);
    try {
      await _player.stop();
      await _player.play(AssetSource(sound.asset.replaceFirst('assets/', '')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تعذر تشغيل الصوت التجريبي على هذا الجهاز',
            style: GoogleFonts.amiri(),
          ),
        ),
      );
    }
  }

  Future<void> _testNotification(String soundId) async {
    final sentNatively = await NotificationService.instance.showTest(
      title: 'تجربة تنبيه سراج',
      body: 'هكذا سيظهر تذكير الأذان والأذكار على جهازك.',
      soundId: soundId,
    );
    if (!mounted) return;
    if (!sentNatively) {
      await _previewSound(soundId);
    }
  }

  Future<void> _openEditor({
    CustomReminder? existing,
    String? prefillText,
    int? prefillInterval,
    String? prefillSound,
  }) async {
    final draft = await showDialog<_ReminderDraft>(
      context: context,
      builder: (_) => _ReminderEditorDialog(
        existing: existing,
        prefillText: prefillText,
        prefillInterval: prefillInterval,
        prefillSound: prefillSound,
        onPreview: _previewSound,
      ),
    );
    if (draft == null || !mounted) return;
    final notifier = ref.read(remindersProvider.notifier);
    if (existing == null) {
      await notifier.addCustomReminder(
        text: draft.text,
        intervalMinutes: draft.intervalMinutes,
        soundId: draft.soundId,
        enabled: draft.enabled,
      );
    } else {
      await notifier.updateCustomReminder(
        existing.id,
        text: draft.text,
        intervalMinutes: draft.intervalMinutes,
        soundId: draft.soundId,
        enabled: draft.enabled,
      );
    }
  }

  Future<void> _confirmDelete(CustomReminder reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'حذف التذكير',
          style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'هل تريد حذف تذكير "${reminder.text}"؟',
          style: GoogleFonts.amiri(fontSize: 15, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('إلغاء', style: GoogleFonts.amiri()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'حذف',
              style: GoogleFonts.amiri(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(remindersProvider.notifier).deleteCustomReminder(reminder.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reminders = ref.watch(remindersProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8);
    final appBar = isDark ? const Color(0xFF1E3A5F) : const Color(0xFF1565A8);
    const gold = Color(0xFFB8922A);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const ResponsiveAppBarTitle(
          icon: Icons.notifications_active_rounded,
          iconColor: Color(0xFFF1DBA8),
          title: 'الأذان والتذكيرات',
          fontSize: 20,
        ),
        actions: [
          IconButton(
            tooltip: 'تجربة التنبيه',
            icon: const Icon(Icons.notifications_rounded,
                color: Color(0xFFF1DBA8)),
            onPressed: () => _testNotification(reminders.adhanSoundId),
          ),
        ],
      ),
      body: !reminders.initialized
          ? const Center(
              child: CircularProgressIndicator(color: gold),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: Responsive.pageInsets(context, top: 14, bottom: 34),
                  children: [
                    _buildIntro(isDark),
                    const SizedBox(height: 14),
                    _buildAdhanCard(reminders, isDark),
                    const SizedBox(height: 14),
                    _buildPresetsCard(reminders, isDark),
                    const SizedBox(height: 14),
                    _buildCustomList(reminders, isDark),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _card(bool isDark, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF132033) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFE1E6EE),
        ),
      ),
      child: child,
    );
  }

  Widget _sectionTitle(bool isDark, IconData icon, String title,
      {String? subtitle, Widget? trailing}) {
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFB8922A).withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.notifications_active_rounded,
              color: Color(0xFFB8922A), size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.amiri(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: text,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.amiri(
                    fontSize: 12.5,
                    color: muted,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing,
        ],
      ],
    );
  }

  Widget _buildIntro(bool isDark) {
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565A8), Color(0xFF2B86D1)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mosque_rounded,
                color: Color(0xFFF1DBA8), size: 25),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اذكر الله في كل حين',
                  style: GoogleFonts.amiri(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'تنبيهات الأذان وأذكار الصلاة على النبي ﷺ والأذكار المتكررة، بأصوات هادئة ومتنوعة.',
                  style: GoogleFonts.amiri(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  NotificationService.instance.supportsNativeScheduling
                      ? 'تعمل التنبيهات في الخلفية وتُعاد جدولتها تلقائياً.'
                      : 'على المتصفح تظهر التذكيرات داخل التطبيق أثناء فتحه.',
                  style: GoogleFonts.amiri(fontSize: 11.5, color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdhanCard(RemindersState reminders, bool isDark) {
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    final adhanSound = ReminderSound.byId(reminders.adhanSoundId);
    return _card(
      isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(
            isDark,
            Icons.mosque_rounded,
            'تنبيه الأذان',
            subtitle: 'تنبيه عند دخول وقت الصلوات المختارة (بناءً على مواقيت موقعك).',
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: const Color(0xFFB8922A),
            title: Text(
              reminders.adhanEnabled ? 'الأذان مفعّل' : 'الأذان متوقف',
              style: GoogleFonts.amiri(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: text,
              ),
            ),
            subtitle: Text(
              'يمكنك اختيار الصلوات والصوت المناسب لك.',
              style: GoogleFonts.amiri(fontSize: 12.5, color: muted),
            ),
            value: reminders.adhanEnabled,
            onChanged: (value) async {
              final granted = await ref
                  .read(remindersProvider.notifier)
                  .setAdhanEnabled(value);
              if (!value || granted || !mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'يرجى السماح بالإشعارات من إعدادات الجهاز ليصل تنبيه الأذان.',
                    style: GoogleFonts.amiri(),
                  ),
                ),
              );
            },
          ),
          if (reminders.adhanEnabled) ...[
            const Divider(),
            Text(
              'الصلوات المفعّلة',
              style: GoogleFonts.amiri(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: text,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kPrayerKeys.map((key) {
                final selected = reminders.prayerEnabled(key);
                return FilterChip(
                  selected: selected,
                  selectedColor:
                      const Color(0xFFB8922A).withValues(alpha: 0.22),
                  checkmarkColor: const Color(0xFFB8922A),
                  label: Text(
                    kPrayerArabicNames[key] ?? key,
                    style: GoogleFonts.amiri(
                      fontSize: 14,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                      color: text,
                    ),
                  ),
                  onSelected: (_) => ref
                      .read(remindersProvider.notifier)
                      .togglePrayer(key),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'صوت التنبيه',
              style: GoogleFonts.amiri(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: text,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: adhanSound.id,
                    isExpanded: true,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    style: GoogleFonts.amiri(fontSize: 15, color: text),
                    dropdownColor:
                        isDark ? const Color(0xFF132033) : Colors.white,
                    items: ReminderSound.all
                        .map(
                          (sound) => DropdownMenuItem(
                            value: sound.id,
                            child: Text(
                              sound.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.amiri(
                                fontSize: 15,
                                color: text,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) async {
                      if (value == null) return;
                      await ref
                          .read(remindersProvider.notifier)
                          .setAdhanSound(value);
                      if (value != 'adhan' && value != 'salawat_voice' && mounted) {
                        await _previewSound(value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'معاينة الصوت',
                  onPressed: () => _previewSound(adhanSound.id),
                  icon: const Icon(Icons.play_arrow_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'ملاحظة: اختيار الصوت يحدد نغمة التنبيه على أندرويد/iOS. يمكنك تجربة التنبيه من زر الجرس أعلى الشاشة.',
              style: GoogleFonts.amiri(
                fontSize: 12,
                color: muted,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPresetsCard(RemindersState reminders, bool isDark) {
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    return _card(
      isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(
            isDark,
            Icons.auto_awesome_rounded,
            'أذكار جاهزة للتذكير',
            subtitle: 'اضغط على أي ذكر لإضافته كتذكير متكرر مع إمكانية تعديله.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presets.map((preset) {
              return ActionChip(
                avatar: const Icon(Icons.add_rounded,
                    size: 17, color: Color(0xFFB8922A)),
                label: Text(
                  preset.label,
                  style: GoogleFonts.amiri(
                    fontSize: 13.5,
                    color: text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : const Color(0xFFF8F5EC),
                side: BorderSide(
                  color: const Color(0xFFB8922A).withValues(alpha: 0.4),
                ),
                onPressed: () => _openEditor(
                  prefillText: preset.text,
                  prefillInterval: preset.intervalMinutes,
                  prefillSound: preset.soundId,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Text(
            'إذا لم يكن هناك تنبيه بعد الإضافة فسيظهر بعد انتهاء المدة المحددة، ويمكنك تفعيله أو إيقافه من القائمة.',
            style: GoogleFonts.amiri(fontSize: 12, color: muted, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomList(RemindersState reminders, bool isDark) {
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    return _card(
      isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(
            isDark,
            Icons.edit_notifications_rounded,
            'تذكيراتي المتكررة',
            subtitle:
                '${reminders.enabledCustomCount} من ${reminders.customReminders.length} تذكير مفعّل',
            trailing: FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                'إضافة',
                style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1565A8),
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (reminders.customReminders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'لا توجد تذكيرات بعد. أضف ذكرك المفضل أو اختر من الأذكار الجاهزة أعلاه.',
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(fontSize: 13.5, color: muted),
              ),
            )
          else
            ...reminders.customReminders.map(
              (reminder) => _buildReminderTile(reminder, isDark),
            ),
        ],
      ),
    );
  }

  Widget _buildReminderTile(CustomReminder reminder, bool isDark) {
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    final sound = ReminderSound.byId(reminder.soundId);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: reminder.enabled
              ? const Color(0xFFB8922A).withValues(alpha: 0.4)
              : (isDark
                  ? Colors.white.withValues(alpha: 0.07)
                  : const Color(0xFFE3E8EF)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.text,
                  style: GoogleFonts.amiri(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: text,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.repeat_rounded,
                            size: 14, color: Color(0xFFB8922A)),
                        const SizedBox(width: 4),
                        Text(
                          formatIntervalArabic(reminder.intervalMinutes),
                          style: GoogleFonts.amiri(
                              fontSize: 12.5, color: muted),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.music_note_rounded,
                            size: 14, color: Color(0xFF1565A8)),
                        const SizedBox(width: 4),
                        Text(
                          sound.label,
                          style: GoogleFonts.amiri(
                              fontSize: 12.5, color: muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'معاينة الصوت',
            visualDensity: VisualDensity.compact,
            onPressed: () => _previewSound(reminder.soundId),
            icon: Icon(Icons.play_circle_outline_rounded,
                color: isDark ? Colors.white70 : const Color(0xFF1565A8)),
          ),
          Switch(
            activeColor: const Color(0xFFB8922A),
            value: reminder.enabled,
            onChanged: (value) => ref
                .read(remindersProvider.notifier)
                .toggleCustomReminder(reminder.id, value),
          ),
          PopupMenuButton<String>(
            tooltip: 'خيارات',
            icon: Icon(Icons.more_vert_rounded,
                color: isDark ? Colors.white70 : const Color(0xFF555555)),
            onSelected: (action) {
              if (action == 'edit') {
                _openEditor(existing: reminder);
              } else if (action == 'delete') {
                _confirmDelete(reminder);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(Icons.edit_rounded, size: 18),
                    const SizedBox(width: 8),
                    Text('تعديل', style: GoogleFonts.amiri()),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    const Icon(Icons.delete_outline_rounded,
                        size: 18, color: Colors.red),
                    const SizedBox(width: 8),
                    Text('حذف',
                        style: GoogleFonts.amiri(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReminderDraft {
  final String text;
  final int intervalMinutes;
  final String soundId;
  final bool enabled;

  const _ReminderDraft({
    required this.text,
    required this.intervalMinutes,
    required this.soundId,
    required this.enabled,
  });
}

class _ReminderEditorDialog extends StatefulWidget {
  const _ReminderEditorDialog({
    required this.onPreview,
    this.existing,
    this.prefillText,
    this.prefillInterval,
    this.prefillSound,
  });

  final CustomReminder? existing;
  final String? prefillText;
  final int? prefillInterval;
  final String? prefillSound;
  final Future<void> Function(String soundId) onPreview;

  @override
  State<_ReminderEditorDialog> createState() => _ReminderEditorDialogState();
}

class _ReminderEditorDialogState extends State<_ReminderEditorDialog> {
  late final TextEditingController _textController;
  late int _interval;
  late String _soundId;
  late bool _enabled;
  String? _error;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.existing?.text ?? widget.prefillText ?? '',
    );
    _interval = widget.existing?.intervalMinutes ??
        widget.prefillInterval ??
        60;
    if (!kIntervalOptions.contains(_interval)) {
      _interval = _nearestInterval(_interval);
    }
    _soundId = widget.existing?.soundId ??
        widget.prefillSound ??
        'chime_golden';
    _enabled = widget.existing?.enabled ?? true;
  }

  int _nearestInterval(int value) {
    var best = kIntervalOptions.first;
    var bestDiff = (best - value).abs();
    for (final option in kIntervalOptions) {
      final diff = (option - value).abs();
      if (diff < bestDiff) {
        best = option;
        bestDiff = diff;
      }
    }
    return best;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'اكتب نص الذكر أو التذكير أولاً');
      return;
    }
    Navigator.pop(
      context,
      _ReminderDraft(
        text: text,
        intervalMinutes: _interval,
        soundId: _soundId,
        enabled: _enabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    final sound = ReminderSound.byId(_soundId);

    return AlertDialog(
      backgroundColor: isDark ? const Color(0xFF132033) : Colors.white,
      title: Text(
        widget.existing == null ? 'إضافة تذكير' : 'تعديل التذكير',
        style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _textController,
                autofocus: true,
                maxLines: 2,
                minLines: 1,
                style: GoogleFonts.amiri(fontSize: 16, color: textColor),
                decoration: InputDecoration(
                  labelText: 'نص الذكر / التذكير',
                  hintText: 'مثال: سبحان الله وبحمده',
                  labelStyle: GoogleFonts.amiri(),
                  hintStyle: GoogleFonts.amiri(color: muted),
                  errorText: _error,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              const SizedBox(height: 14),
              Text(
                'التكرار',
                style: GoogleFonts.amiri(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: _interval,
                isExpanded: true,
                dropdownColor:
                    isDark ? const Color(0xFF132033) : Colors.white,
                style: GoogleFonts.amiri(fontSize: 15, color: textColor),
                decoration: InputDecoration(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: kIntervalOptions
                    .map(
                      (minutes) => DropdownMenuItem(
                        value: minutes,
                        child: Text(
                          formatIntervalArabic(minutes),
                          style: GoogleFonts.amiri(
                              fontSize: 15, color: textColor),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _interval = value);
                },
              ),
              const SizedBox(height: 14),
              Text(
                'الصوت',
                style: GoogleFonts.amiri(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: sound.id,
                      isExpanded: true,
                      dropdownColor:
                          isDark ? const Color(0xFF132033) : Colors.white,
                      style: GoogleFonts.amiri(fontSize: 15, color: textColor),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: ReminderSound.all
                          .map(
                            (item) => DropdownMenuItem(
                              value: item.id,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.amiri(
                                    fontSize: 15, color: textColor),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _soundId = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'معاينة الصوت',
                    onPressed: () => widget.onPreview(_soundId),
                    icon: const Icon(Icons.play_arrow_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: const Color(0xFFB8922A),
                title: Text(
                  'تفعيل التذكير فوراً',
                  style: GoogleFonts.amiri(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                subtitle: Text(
                  'يمكنك إيقافه أو تفعيله في أي وقت من القائمة.',
                  style: GoogleFonts.amiri(fontSize: 12, color: muted),
                ),
                value: _enabled,
                onChanged: (value) => setState(() => _enabled = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('إلغاء', style: GoogleFonts.amiri()),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF1565A8),
            foregroundColor: Colors.white,
          ),
          child: Text(
            widget.existing == null ? 'إضافة التذكير' : 'حفظ التعديلات',
            style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

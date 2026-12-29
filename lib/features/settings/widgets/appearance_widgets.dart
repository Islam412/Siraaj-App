import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/ui/appearance_models.dart';

/// Result returned by the custom color picker.
/// [changed] is false when the user cancelled; [value] is `null` when the
/// user asked to restore the default (derived) color.
class ColorPickResult {
  final bool changed;
  final int? value;

  const ColorPickResult({required this.changed, this.value});
}

const List<int> kSiraajPresetColors = [
  0xFF1565A8,
  0xFF1B7F5C,
  0xFF283593,
  0xFF5B3E96,
  0xFF8E244D,
  0xFF00796B,
  0xFF455A64,
  0xFFB85C00,
  0xFF4E7A27,
  0xFF3949AB,
  0xFFB8922A,
  0xFFD4AC4E,
  0xFFC62828,
  0xFFE38B00,
  0xFF2E7D32,
  0xFF00897B,
  0xFF6A4C93,
  0xFFB3476C,
  0xFF0288D1,
  0xFF6D4C41,
  0xFF1A1A1A,
  0xFFF5F6F8,
  0xFFFFFFFF,
  0xFF0B1623,
  0xFF132033,
  0xFFF0E8D8,
];

class SiraajColorPickerDialog extends StatefulWidget {
  final String title;
  final Color initial;
  final bool allowReset;

  const SiraajColorPickerDialog({
    super.key,
    required this.title,
    required this.initial,
    this.allowReset = true,
  });

  @override
  State<SiraajColorPickerDialog> createState() =>
      _SiraajColorPickerDialogState();
}

class _SiraajColorPickerDialogState extends State<SiraajColorPickerDialog> {
  late Color _color;
  late final TextEditingController _hexController;

  @override
  void initState() {
    super.initState();
    _color = widget.initial;
    _hexController = TextEditingController(
      text: appearanceColorHex(widget.initial.toARGB32()),
    );
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _setColor(Color color) {
    setState(() => _color = color);
    final hex = appearanceColorHex(color.toARGB32());
    if (_hexController.text.toUpperCase() != hex) {
      _hexController.text = hex;
    }
  }

  void _applyHex(String raw) {
    final parsed = parseAppearanceColor(raw);
    if (parsed != null) {
      setState(() => _color = Color(parsed));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF132033) : Colors.white;
    final text = isDark ? const Color(0xFFF0E8D8) : const Color(0xFF1A1A1A);
    final muted = isDark ? const Color(0xFF9FB0CA) : const Color(0xFF5F6B7A);
    final r = (_color.r * 255).round();
    final g = (_color.g * 255).round();
    final b = (_color.b * 255).round();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430, maxHeight: 640),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: text.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: AppText.amiri(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close_rounded, color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'ألوان جاهزة',
                  style: AppText.amiri(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kSiraajPresetColors.map((value) {
                    final color = Color(value);
                    final selected = _color.toARGB32() == value;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _setColor(color),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected
                                ? (isDark ? Colors.white : Colors.black)
                                : text.withValues(alpha: 0.18),
                            width: selected ? 2.5 : 1,
                          ),
                        ),
                        child: selected
                            ? Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: color.computeLuminance() > 0.55
                                    ? Colors.black
                                    : Colors.white,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _hexController,
                        textDirection: TextDirection.ltr,
                        style: AppText.amiri(
                          fontSize: 14,
                          color: text,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          labelText: 'كود اللون (#RRGGBB)',
                          labelStyle: AppText.amiri(color: muted, fontSize: 12),
                        ),
                        onSubmitted: _applyHex,
                        onChanged: _applyHex,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _sliderRow('أحمر', r, (v) {
                  _setColor(Color.fromARGB(255, v, g, b));
                }, text, muted),
                _sliderRow('أخضر', g, (v) {
                  _setColor(Color.fromARGB(255, r, v, b));
                }, text, muted),
                _sliderRow('أزرق', b, (v) {
                  _setColor(Color.fromARGB(255, r, g, v));
                }, text, muted),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (widget.allowReset)
                      TextButton.icon(
                        onPressed: () => Navigator.pop(
                          context,
                          const ColorPickResult(changed: true, value: null),
                        ),
                        icon: const Icon(Icons.restart_alt_rounded, size: 18),
                        label: Text(
                          'إعادة للافتراضي',
                          style: AppText.amiri(fontWeight: FontWeight.bold),
                        ),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'إلغاء',
                        style: AppText.amiri(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 6),
                    FilledButton(
                      onPressed: () => Navigator.pop(
                        context,
                        ColorPickResult(
                          changed: true,
                          value: _color.toARGB32(),
                        ),
                      ),
                      child: Text(
                        'تطبيق',
                        style: AppText.amiri(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sliderRow(
    String label,
    int value,
    ValueChanged<int> onChanged,
    Color text,
    Color muted,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Text(
            label,
            style: AppText.amiri(fontSize: 12.5, color: muted),
          ),
        ),
        Expanded(
          child: Slider(
            value: value.toDouble().clamp(0, 255),
            min: 0,
            max: 255,
            divisions: 255,
            activeColor: _color,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(
          width: 34,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: AppText.amiri(
              fontSize: 12,
              color: text,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

Future<ColorPickResult?> showSiraajColorPicker(
  BuildContext context, {
  required String title,
  required Color initial,
  bool allowReset = true,
}) {
  return showDialog<ColorPickResult>(
    context: context,
    builder: (_) => SiraajColorPickerDialog(
      title: title,
      initial: initial,
      allowReset: allowReset,
    ),
  );
}

/// Live visual preview that reflects every appearance control instantly.
class LiveAppearancePreview extends StatelessWidget {
  final EffectiveAppearance effective;

  /// When false, palette resolution uses the currently applied appearance
  /// (shown as a card inside the already-themed app).
  final bool standalone;

  const LiveAppearancePreview({
    super.key,
    required this.effective,
    this.standalone = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = SiraajPalette.resolve(
      isDark: effective.themeMode == 'dark' ||
          (effective.themeMode == 'system' &&
              MediaQuery.platformBrightnessOf(context) == Brightness.dark),
      primarySeed: kColorPaletteOptions[effective.paletteIndex].primary,
      accentSeed: kAccentOptions[effective.accentIndex].color,
      primaryOverride: effective.primaryOverride,
      accentOverride: effective.accentOverride,
      backgroundOverride: effective.backgroundOverride,
      surfaceOverride: effective.surfaceOverride,
      fieldOverride: effective.fieldOverride,
      textOverride: effective.textOverride,
    );
    final bodyFont = effective.fontFamily;
    final headingFont = effective.headingFontFamily;
    final radius = effective.radius;

    final background = effective.gradientBackground
        ? BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                palette.background,
                Color.lerp(
                  palette.background,
                  palette.primary,
                  palette.isDark ? 0.20 : 0.11,
                )!,
              ],
            ),
          )
        : BoxDecoration(color: palette.background);

    Widget fieldPreview() {
      final borderColor = palette.border;
      final focused = palette.primary;
      TextStyle style = TextStyle(
        fontFamily: bodyFont,
        fontSize: 13,
        color: palette.muted,
      );
      switch (effective.inputStyle) {
        case 'outlined':
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius.clamp(4, 26)),
              border: Border.all(
                color: focused.withValues(alpha: 0.65),
                width: 1.3,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 18, color: palette.accent),
                const SizedBox(width: 8),
                Text('حقل إدخال محدد', style: style),
              ],
            ),
          );
        case 'underline':
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: focused, width: 1.6),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 18, color: palette.accent),
                const SizedBox(width: 8),
                Text('حقل إدخال بخط سفلي', style: style),
              ],
            ),
          );
        default:
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: palette.surfaceAlt,
              borderRadius: BorderRadius.circular(radius.clamp(4, 26)),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 18, color: palette.accent),
                const SizedBox(width: 8),
                Text('حقل إدخال مملوء', style: style),
              ],
            ),
          );
      }
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                color: palette.appBar,
                child: Row(
                  children: [
                    Icon(Icons.auto_stories_rounded,
                        color: palette.onPrimary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'معاينة حية · سراج',
                        style: TextStyle(
                          fontFamily: headingFont,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: palette.onPrimary,
                        ),
                      ),
                    ),
                    Icon(Icons.settings_outlined,
                        color: palette.onPrimary.withValues(alpha: 0.85),
                        size: 18),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
                            style: TextStyle(
                              fontFamily: headingFont,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: palette.text,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'نموذج نص للبطاقة بالخط المختار وحجم ${(effective.fontScale * 100).round()}% — كل التعديلات تظهر هنا فوراً.',
                            style: TextStyle(
                              fontFamily: bodyFont,
                              fontSize: 12.5 * effective.fontScale.clamp(0.9, 1.3),
                              color: palette.muted,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: palette.primary,
                                  borderRadius:
                                      BorderRadius.circular(radius.clamp(4, 28)),
                                ),
                                child: Text(
                                  'زر رئيسي',
                                  style: TextStyle(
                                    fontFamily: headingFont,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: palette.onPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: palette.accent.withValues(alpha: 0.18),
                                  borderRadius:
                                      BorderRadius.circular(radius.clamp(4, 28)),
                                  border: Border.all(color: palette.accent),
                                ),
                                child: Text(
                                  'تمييز',
                                  style: TextStyle(
                                    fontFamily: bodyFont,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: palette.text,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Icon(Icons.favorite_rounded,
                                  color: palette.accent, size: 18),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    fieldPreview(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ColorControlTile extends StatelessWidget {
  final String label;
  final String hint;
  final int? value;
  final Color fallback;
  final Color text;
  final Color muted;
  final Color border;
  final Color accent;
  final ValueChanged<int?> onChanged;

  const ColorControlTile({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.fallback,
    required this.text,
    required this.muted,
    required this.border,
    required this.accent,
    required this.onChanged,
  });

  Color get _current => value == null ? fallback : Color(value!);

  Future<void> _pick(BuildContext context) async {
    final result = await showSiraajColorPicker(
      context,
      title: label,
      initial: _current,
      allowReset: true,
    );
    if (result == null || !result.changed) return;
    onChanged(result.value);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: fallback.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _pick(context),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _current,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: text.withValues(alpha: 0.25)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        style: AppText.amiri(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (value != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          appearanceColorHex(value!),
                          textDirection: TextDirection.ltr,
                          style: AppText.amiri(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: text,
                          ),
                        ),
                      ),
                  ],
                ),
                Text(
                  hint,
                  style: AppText.amiri(fontSize: 11.5, color: muted),
                ),
              ],
            ),
          ),
          if (value != null)
            IconButton(
              tooltip: 'إعادة للافتراضي',
              visualDensity: VisualDensity.compact,
              onPressed: () => onChanged(null),
              icon: Icon(Icons.restart_alt_rounded, size: 19, color: muted),
            ),
          TextButton(
            onPressed: () => _pick(context),
            child: Text(
              'تغيير',
              style: AppText.amiri(fontWeight: FontWeight.bold, color: accent),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared visual controls (custom colors, heading font, field style and
/// background style) used by both the user appearance screen and the admin
/// global appearance tab.
class AppearanceExtraControls extends StatelessWidget {
  final int? primaryColor;
  final int? accentColor;
  final int? backgroundColor;
  final int? surfaceColor;
  final int? fieldColor;
  final int? textColor;
  final String? headingFontFamily;
  final String inputStyle;
  final String backgroundStyle;

  final Color fallbackPrimary;
  final Color fallbackAccent;
  final Color fallbackBackground;
  final Color fallbackSurface;
  final Color fallbackField;
  final Color fallbackText;

  final Color text;
  final Color muted;
  final Color border;
  final Color accent;

  final ValueChanged<int?> onPrimaryColorChanged;
  final ValueChanged<int?> onAccentColorChanged;
  final ValueChanged<int?> onBackgroundColorChanged;
  final ValueChanged<int?> onSurfaceColorChanged;
  final ValueChanged<int?> onFieldColorChanged;
  final ValueChanged<int?> onTextColorChanged;
  final ValueChanged<String?> onHeadingFontChanged;
  final ValueChanged<String> onInputStyleChanged;
  final ValueChanged<String> onBackgroundStyleChanged;

  const AppearanceExtraControls({
    super.key,
    required this.primaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.fieldColor,
    required this.textColor,
    required this.headingFontFamily,
    required this.inputStyle,
    required this.backgroundStyle,
    required this.fallbackPrimary,
    required this.fallbackAccent,
    required this.fallbackBackground,
    required this.fallbackSurface,
    required this.fallbackField,
    required this.fallbackText,
    required this.text,
    required this.muted,
    required this.border,
    required this.accent,
    required this.onPrimaryColorChanged,
    required this.onAccentColorChanged,
    required this.onBackgroundColorChanged,
    required this.onSurfaceColorChanged,
    required this.onFieldColorChanged,
    required this.onTextColorChanged,
    required this.onHeadingFontChanged,
    required this.onInputStyleChanged,
    required this.onBackgroundStyleChanged,
  });

  Widget _label(String value) => Text(
        value,
        style: AppText.amiri(
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
          color: text,
        ),
      );

  Widget _chip({
    required bool selected,
    required String label,
    required VoidCallback onTap,
    String? fontFamily,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: selected ? 0.20 : 0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accent : accent.withValues(alpha: 0.25),
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: fontFamily ?? AppText.fontFamily,
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: text,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label('ألوان مخصصة (تتحكم في كل الواجهة)'),
        const SizedBox(height: 4),
        Text(
          'اختر أي لون تريده لكل جزء؛ عند تركه "افتراضي" يُستخدم اللون المشتق من لوحة الألوان.',
          style: AppText.amiri(fontSize: 11.5, color: muted, height: 1.5),
        ),
        const SizedBox(height: 8),
        ColorControlTile(
          label: 'اللون الأساسي',
          hint: 'الأزرار وشريط التطبيق والعناوين',
          value: primaryColor,
          fallback: fallbackPrimary,
          text: text,
          muted: muted,
          border: border,
          accent: accent,
          onChanged: onPrimaryColorChanged,
        ),
        ColorControlTile(
          label: 'لون التمييز',
          hint: 'اللمسات الذهبية والشارات والحدود',
          value: accentColor,
          fallback: fallbackAccent,
          text: text,
          muted: muted,
          border: border,
          accent: accent,
          onChanged: onAccentColorChanged,
        ),
        ColorControlTile(
          label: 'الخلفية',
          hint: 'خلفية كل الشاشات',
          value: backgroundColor,
          fallback: fallbackBackground,
          text: text,
          muted: muted,
          border: border,
          accent: accent,
          onChanged: onBackgroundColorChanged,
        ),
        ColorControlTile(
          label: 'البطاقات والأسطح',
          hint: 'لون الكروت والحوارات والقوائم',
          value: surfaceColor,
          fallback: fallbackSurface,
          text: text,
          muted: muted,
          border: border,
          accent: accent,
          onChanged: onSurfaceColorChanged,
        ),
        ColorControlTile(
          label: 'الحقول',
          hint: 'خلفية مربعات الإدخال',
          value: fieldColor,
          fallback: fallbackField,
          text: text,
          muted: muted,
          border: border,
          accent: accent,
          onChanged: onFieldColorChanged,
        ),
        ColorControlTile(
          label: 'النصوص',
          hint: 'لون النصوص الأساسية',
          value: textColor,
          fallback: fallbackText,
          text: text,
          muted: muted,
          border: border,
          accent: accent,
          onChanged: onTextColorChanged,
        ),
        const SizedBox(height: 10),
        _label('خط العناوين (مستقل عن خط النصوص)'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip(
              selected: headingFontFamily == null,
              label: 'نفس خط النصوص',
              onTap: () => onHeadingFontChanged(null),
            ),
            ...kFontFamilyOptions.map(
              (option) => _chip(
                selected: headingFontFamily == option.id,
                label: option.label,
                fontFamily: option.id,
                onTap: () => onHeadingFontChanged(option.id),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _label('أسلوب حقول الإدخال'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kInputStyleOptions
              .map(
                (style) => _chip(
                  selected: inputStyle == style,
                  label: inputStyleLabel(style),
                  onTap: () => onInputStyleChanged(style),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 14),
        _label('نمط الخلفية'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kBackgroundStyleOptions
              .map(
                (style) => _chip(
                  selected: backgroundStyle == style,
                  label: backgroundStyleLabel(style),
                  onTap: () => onBackgroundStyleChanged(style),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

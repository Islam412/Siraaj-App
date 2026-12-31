import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_text.dart';
import 'app_icon_image.dart';
import 'appearance_models.dart';

/// Shared icon picker used by both the admin dashboard (with optional upload of
/// a custom image) and the regular user appearance screen (fixed bundled icons
/// only). Returns:
/// - a non-empty icon source string when an icon is selected/uploaded,
/// - an empty string to restore the default icon,
/// - null when cancelled.
Future<String?> showSiraajIconPickerDialog({
  required BuildContext context,
  required String title,
  required String subtitle,
  required String currentIcon,
  required bool allowUpload,
  required Color surface,
  required Color text,
  required Color muted,
  required Color accent,
  required Color border,
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => _SiraajIconPickerDialog(
      title: title,
      subtitle: subtitle,
      currentIcon: currentIcon,
      allowUpload: allowUpload,
      surface: surface,
      text: text,
      muted: muted,
      accent: accent,
      border: border,
    ),
  );
}

class _SiraajIconPickerDialog extends StatefulWidget {
  final String title;
  final String subtitle;
  final String currentIcon;
  final bool allowUpload;
  final Color surface;
  final Color text;
  final Color muted;
  final Color accent;
  final Color border;

  const _SiraajIconPickerDialog({
    required this.title,
    required this.subtitle,
    required this.currentIcon,
    required this.allowUpload,
    required this.surface,
    required this.text,
    required this.muted,
    required this.accent,
    required this.border,
  });

  @override
  State<_SiraajIconPickerDialog> createState() =>
      _SiraajIconPickerDialogState();
}

class _SiraajIconPickerDialogState extends State<_SiraajIconPickerDialog> {
  bool _uploading = false;
  String? _error;

  Future<void> _pickUpload() async {
    setState(() {
      _uploading = true;
      _error = null;
    });
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 256,
        maxHeight: 256,
        imageQuality: 80,
      );
      if (picked == null) {
        if (mounted) setState(() => _uploading = false);
        return;
      }
      final bytes = await picked.readAsBytes();
      if (bytes.length > 500000) {
        if (mounted) {
          setState(() {
            _uploading = false;
            _error = 'حجم الصورة كبير جداً، اختر صورة أصغر.';
          });
        }
        return;
      }
      final dataUri = iconDataUriFromBytes(bytes);
      if (dataUri == null) {
        if (mounted) {
          setState(() {
            _uploading = false;
            _error = 'صيغة الصورة غير مدعومة. استخدم PNG أو JPG.';
          });
        }
        return;
      }
      if (mounted) {
        Navigator.pop(context, dataUri);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _uploading = false;
          _error = 'تعذّر اختيار الصورة من الجهاز.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = kAppIconOptions;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: widget.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 660),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.title,
                  style: AppText.amiri(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: widget.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.subtitle,
                  style: AppText.amiri(fontSize: 12.5, color: widget.muted),
                ),
                if (widget.allowUpload) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _uploading ? null : _pickUpload,
                    icon: _uploading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload_file_rounded),
                    label: Text(
                      _uploading
                          ? 'جارٍ تجهيز الصورة...'
                          : 'رفع أيقونة مخصصة من الجهاز',
                      style: AppText.amiri(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: widget.accent,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      side: BorderSide(
                        color: widget.accent.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: AppText.amiri(
                        fontSize: 12,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 12),
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final option = options[index];
                      final selected = widget.currentIcon == option.asset;
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.pop(context, option.asset),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: selected
                                ? widget.accent.withValues(alpha: 0.16)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? widget.accent : widget.border,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: SiraajIconImage(
                                  option.asset,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.image_not_supported_outlined,
                                    color: widget.muted,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                option.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.amiri(
                                  fontSize: 11.5,
                                  color: widget.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'إلغاء',
                        style: AppText.amiri(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 6),
                    TextButton(
                      onPressed: () => Navigator.pop(context, ''),
                      child: Text(
                        'استعادة الافتراضية',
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
}

/// Convenience used by tests/tools to check upload bytes without the UI.
String? customIconDataUriFromBytes(Uint8List bytes) =>
    iconDataUriFromBytes(bytes);

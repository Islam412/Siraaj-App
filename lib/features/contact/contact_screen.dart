import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/content/content_providers.dart';
import '../../../core/theme/app_palette.dart';

class ContactScreen extends ConsumerWidget {
  const ContactScreen({super.key});

  static const String developerName = 'مهندس اسلام حمدى';
  static const String developerRole = 'مطور التطبيق';
  static const String intro =
      'يسعدني تواصلكم لأي اقتراحات أو ملاحظات أو دعم فني حول تطبيق سراج.';

  Future<void> _openLink(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تعذر فتح الرابط: $url',
            style: TextStyle(fontFamily: 'Amiri', fontSize: 15),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _copyValue(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم نسخ: $value',
          style: TextStyle(fontFamily: 'Amiri', fontSize: 15),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  _ContactItem _fromMap(Map<String, String> map) {
    final title = (map['title'] ?? '').trim();
    final key = title.toLowerCase();
    IconData icon = Icons.link_rounded;
    Color color = AppColors.primary;
    if (key.contains('github')) {
      icon = Icons.code_rounded;
      color = AppColors.primaryDark;
    } else if (key.contains('linkedin')) {
      icon = Icons.work_outline_rounded;
      color = const Color(0xFF0A66C2);
    } else if (key.contains('facebook')) {
      icon = Icons.facebook_rounded;
      color = const Color(0xFF1877F2);
    } else if (key.contains('instagram')) {
      icon = Icons.camera_alt_outlined;
      color = AppColors.danger;
    } else if (key.contains('واتساب') || key.contains('whatsapp')) {
      icon = Icons.chat_rounded;
      color = AppColors.success;
    } else if (key.contains('هاتف') || key.contains('phone')) {
      icon = Icons.phone_outlined;
      color = AppColors.accent;
    } else if (key.contains('بريد') || key.contains('email')) {
      icon = Icons.email_outlined;
      color = AppColors.danger;
    } else if (key.contains('معرض') || key.contains('portfolio')) {
      icon = Icons.language_rounded;
      color = AppColors.primary;
    }
    final copy = (map['copyValue'] ?? '').trim();
    return _ContactItem(
      title: title,
      subtitle: map['subtitle'] ?? '',
      value: map['value'] ?? '',
      url: map['url'] ?? '',
      icon: icon,
      color: color,
      copyValue: copy.isEmpty ? null : copy,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final contactLinks = ref.watch(contentProvider).contactLinks;
    final items = contactLinks.map(_fromMap).toList();
    final bg = isDark ? AppColors.background : AppColors.background;
    final card = isDark ? AppColors.surface : Colors.white;
    final textColor =
        isDark ? AppColors.text : AppColors.text;
    final muted = isDark ? AppColors.muted : AppColors.muted;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.appBar : AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'تواصل مع المطور',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontFamily: 'Amiri', fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final horizontal = width < 480
                ? 14.0
                : width < 900
                    ? 22.0
                    : 32.0;
            final contentWidth = (width - horizontal * 2).clamp(0.0, 1120.0);
            final columns = contentWidth >= 920
                ? 3
                : contentWidth >= 580
                    ? 2
                    : 1;
            const gap = 12.0;
            final cardWidth = (contentWidth - gap * (columns - 1)) / columns;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(horizontal, 16, horizontal, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHero(context, isDark, width),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 22,
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'وسائل التواصل',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: Text(
                            'لا توجد وسائل تواصل مضافة حالياً.',
                            style: TextStyle(
                                fontFamily: 'Amiri', fontSize: 15, color: muted),
                          ),
                        ),
                      Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: items
                            .map(
                              (item) => SizedBox(
                                width: cardWidth,
                                child: _ContactCard(
                                  item: item,
                                  card: card,
                                  textColor: textColor,
                                  muted: muted,
                                  isDark: isDark,
                                  onOpen: () => _openLink(context, item.url),
                                  onCopy: item.copyValue == null
                                      ? null
                                      : () =>
                                          _copyValue(context, item.copyValue!),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '© 2026 Siraaj — جميع الحقوق محفوظة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontFamily: 'Amiri', fontSize: 13, color: muted),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, bool isDark, double width) {
    final compact = width < 520;
    final avatar = Container(
      width: 80,
      height: 80,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.18),
        border: Border.all(
          color: AppColors.accentLight.withValues(alpha: 0.9),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/developer.jpg',
          width: 74,
          height: 74,
          fit: BoxFit.cover,
          semanticLabel: 'صورة $developerName',
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.primary,
            alignment: Alignment.center,
            child: Text(
              'إ',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
    final info = Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          developerName,
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: compact ? 27 : 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          developerRole,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 16,
            color: AppColors.accentLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          intro,
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 15,
            height: 1.5,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(compact ? 18 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.appBar, AppColors.primaryDark]
              : [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: compact
          ? Column(children: [avatar, const SizedBox(height: 14), info])
          : Row(
              children: [
                avatar,
                const SizedBox(width: 20),
                Expanded(child: info),
              ],
            ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.item,
    required this.card,
    required this.textColor,
    required this.muted,
    required this.isDark,
    required this.onOpen,
    this.onCopy,
  });

  final _ContactItem item;
  final Color card;
  final Color textColor;
  final Color muted;
  final bool isDark;
  final VoidCallback onOpen;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: card,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  item.icon,
                  color: item.color == AppColors.primaryDark && isDark
                      ? Colors.white
                      : item.color,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    Text(
                      item.subtitle,
                      style: TextStyle(
                          fontFamily: 'Amiri', fontSize: 12, color: muted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.value,
                      textDirection: TextDirection.ltr,
                      softWrap: true,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        fontFamily: 'monospace',
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.open_in_new_rounded, size: 18, color: muted),
                  if (onCopy != null)
                    IconButton(
                      tooltip: 'نسخ',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      onPressed: onCopy,
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 17,
                        color: muted,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactItem {
  const _ContactItem({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.url,
    required this.icon,
    required this.color,
    this.copyValue,
  });

  final String title;
  final String subtitle;
  final String value;
  final String url;
  final IconData icon;
  final Color color;
  final String? copyValue;
}

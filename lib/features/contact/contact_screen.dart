import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  static const String developerName = 'مهندس اسلام حمدى';
  static const String developerRole = 'مطور التطبيق';
  static const String intro =
      'يسعدني تواصلكم لأي اقتراحات أو ملاحظات أو دعم فني حول تطبيق سراج.';

  static const List<_ContactItem> _items = [
    _ContactItem(
      title: 'معرض الأعمال',
      subtitle: 'Portfolio',
      value: 'islam-portfolio-phi.vercel.app',
      url: 'https://islam-portfolio-phi.vercel.app/',
      icon: Icons.language_rounded,
      color: Color(0xFF1565A8),
    ),
    _ContactItem(
      title: 'GitHub',
      subtitle: 'المشاريع والأكواد',
      value: 'github.com/Islam412',
      url: 'https://github.com/Islam412',
      icon: Icons.code_rounded,
      color: Color(0xFF24292F),
    ),
    _ContactItem(
      title: 'LinkedIn',
      subtitle: 'الملف المهني',
      value: 'linkedin.com/in/islam-hamdy-62a94826b',
      url: 'https://www.linkedin.com/in/islam-hamdy-62a94826b/',
      icon: Icons.work_outline_rounded,
      color: Color(0xFF0A66C2),
    ),
    _ContactItem(
      title: 'Facebook',
      subtitle: 'صفحة إسلام حمدي',
      value: 'Islam Hamdy',
      url:
          'https://www.facebook.com/people/Islam-Hamdy/pfbid02FXF5z1XE1H55YmmTCX9WxEZLkw34uY44hGGp6n4fFQngG3QEWLjadRYtEBKde6SBl/?rdid=9h3iznnjA6GMPXz6&share_url=https%3A%2F%2Fwww.facebook.com%2Fshare%2F1CuCrx4qPs%2F',
      icon: Icons.facebook_rounded,
      color: Color(0xFF1877F2),
    ),
    _ContactItem(
      title: 'Instagram',
      subtitle: 'حساب إنستجرام',
      value: '@islam_hamdy412',
      url: 'https://www.instagram.com/islam_hamdy412',
      icon: Icons.camera_alt_outlined,
      color: Color(0xFFE1306C),
    ),
    _ContactItem(
      title: 'واتساب',
      subtitle: 'WhatsApp',
      value: '01127782279',
      url: 'https://wa.me/201127782279',
      icon: Icons.chat_rounded,
      color: Color(0xFF25D366),
      copyValue: '01127782279',
    ),
    _ContactItem(
      title: 'الهاتف',
      subtitle: 'Phone',
      value: '01127782279',
      url: 'tel:01127782279',
      icon: Icons.phone_outlined,
      color: Color(0xFFB8922A),
      copyValue: '01127782279',
    ),
    _ContactItem(
      title: 'البريد الإلكتروني',
      subtitle: 'Email',
      value: 'islam.124.hamdy@gmail.com',
      url: 'mailto:islam.124.hamdy@gmail.com',
      icon: Icons.email_outlined,
      color: Color(0xFFD93025),
      copyValue: 'islam.124.hamdy@gmail.com',
    ),
  ];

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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8);
    final card = isDark ? const Color(0xFF132033) : Colors.white;
    final textColor =
        isDark ? const Color(0xFFF0E8D8) : const Color(0xFF1A1A1A);
    final muted = isDark ? const Color(0xFF9FB0CA) : const Color(0xFF6B7280);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor:
            isDark ? const Color(0xFF1E3A5F) : const Color(0xFF1565A8),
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
                              color: const Color(0xFFB8922A),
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
                      Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: _items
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
          color: const Color(0xFFD4AC4E).withValues(alpha: 0.9),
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
            color: const Color(0xFF1565A8),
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
            color: const Color(0xFFD4AC4E),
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
              ? const [Color(0xFF1E3A5F), Color(0xFF0F2942)]
              : const [Color(0xFF1565A8), Color(0xFF2180CC)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565A8).withValues(alpha: 0.18),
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
                  : const Color(0xFFE5E7EB),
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
                  color: item.color == const Color(0xFF24292F) && isDark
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
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1565A8),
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

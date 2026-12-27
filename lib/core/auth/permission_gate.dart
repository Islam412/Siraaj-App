import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth_providers.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';

class PermissionGate extends ConsumerWidget {
  final String permission;
  final Widget child;
  final bool Function(AuthState auth)? allow;

  const PermissionGate({
    super.key,
    required this.permission,
    required this.child,
    this.allow,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (allow?.call(auth) ?? auth.can(permission)) return child;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.background;
    final text = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.appBar : AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          'غير مصرح',
          style: AppText.amiri(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 54,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'ليست لديك صلاحية لهذا القسم',
                textAlign: TextAlign.center,
                style: AppText.amiri(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'اطلب من المشرف العام منحك الصلاحية المناسبة من لوحة التحكم.',
                textAlign: TextAlign.center,
                style: AppText.amiri(fontSize: 15, color: muted, height: 1.6),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => context.go('/'),
                icon: const Icon(Icons.home_rounded),
                label: Text(
                  'العودة للرئيسية',
                  style: AppText.amiri(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

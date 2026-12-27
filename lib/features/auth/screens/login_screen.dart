import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_models.dart';
import '../../../core/auth/auth_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

/// Login is only used to enter the admin dashboard.
class LoginScreen extends ConsumerStatefulWidget {
  /// Called after a successful login that has dashboard permission.
  final VoidCallback? onLoggedIn;

  const LoginScreen({super.key, this.onLoggedIn});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final notifier = ref.read(authProvider.notifier);
      await notifier.login(
        _identifierController.text,
        _passwordController.text,
      );
      final auth = ref.read(authProvider);
      if (!auth.canAccessDashboard) {
        await notifier.logout();
        if (mounted) {
          setState(() {
            _error =
                'هذا الحساب لا يملك صلاحية الدخول إلى لوحة التحكم. اطلب من المشرف العام منحه الصلاحية.';
          });
        }
        return;
      }
      widget.onLoggedIn?.call();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر تسجيل الدخول، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.background;
    final surface = isDark ? AppColors.surface : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    final gold = AppColors.accent;
    final blue = AppColors.primary;

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [AppColors.primaryDark, AppColors.background]
                      : [AppColors.surfaceAlt, AppColors.background],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: Responsive.pageInsets(context, bottom: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: () => context.go('/'),
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: Text(
                            'العودة للتطبيق',
                            style:
                                AppText.amiri(fontWeight: FontWeight.bold),
                          ),
                          style: TextButton.styleFrom(foregroundColor: blue),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : AppColors.border,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: isDark ? 0.35 : 0.08),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.fromLTRB(20, 26, 20, 20),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: isDark
                                      ? [
                                          AppColors.appBar,
                                          AppColors.primaryDark
                                        ]
                                      : [
                                          AppColors.primary,
                                          AppColors.primaryLight
                                        ],
                                ),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 68,
                                    height: 68,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          Colors.white.withValues(alpha: 0.14),
                                      border: Border.all(
                                        color: AppColors.accentLight
                                            .withValues(alpha: 0.85),
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.admin_panel_settings_rounded,
                                      color: AppColors.accentSoft,
                                      size: 36,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'دخول لوحة التحكم',
                                    style: AppText.amiri(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'للمشرف العام أو الحساب المصرح له حسب الدور والصلاحيات — تطبيق سراج يعمل بدون تسجيل دخول.',
                                    textAlign: TextAlign.center,
                                    style: AppText.amiri(
                                      fontSize: 13,
                                      color: Colors.white70,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 18, 20, 22),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (_error != null) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withValues(
                                            alpha: isDark ? 0.18 : 0.09,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: Colors.red
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.error_outline,
                                              color: Colors.redAccent,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _error!,
                                                style: AppText.amiri(
                                                  fontSize: 13.5,
                                                  color: isDark
                                                      ? Colors.red.shade100
                                                      : Colors.red.shade800,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    TextFormField(
                                      controller: _identifierController,
                                      enabled: !_loading,
                                      textInputAction: TextInputAction.next,
                                      style:
                                          AppText.amiri(color: textColor),
                                      decoration: _inputDecoration(
                                        label: 'اسم المستخدم أو البريد',
                                        icon: Icons.person_outline_rounded,
                                        isDark: isDark,
                                      ),
                                      validator: (v) =>
                                          (v == null || v.trim().isEmpty)
                                              ? 'أدخل اسم المستخدم'
                                              : null,
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: _passwordController,
                                      enabled: !_loading,
                                      obscureText: _obscure,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
                                      style:
                                          AppText.amiri(color: textColor),
                                      decoration: _inputDecoration(
                                        label: 'كلمة المرور',
                                        icon: Icons.lock_outline_rounded,
                                        isDark: isDark,
                                        suffix: IconButton(
                                          onPressed: () => setState(
                                              () => _obscure = !_obscure),
                                          icon: Icon(
                                            _obscure
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            size: 20,
                                            color: muted,
                                          ),
                                        ),
                                      ),
                                      validator: (v) => (v == null || v.isEmpty)
                                          ? 'أدخل كلمة المرور'
                                          : null,
                                    ),
                                    const SizedBox(height: 16),
                                    ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(minHeight: 50),
                                      child: ElevatedButton.icon(
                                        onPressed: _loading ? null : _submit,
                                        icon: _loading
                                            ? const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Icon(Icons.login_rounded),
                                        label: Text(
                                          _loading
                                              ? 'جارٍ الدخول...'
                                              : 'دخول لوحة التحكم',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppText.amiri(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: blue,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12, horizontal: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.info_outline_rounded,
                                            size: 15, color: gold),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            'يمكن للمشرف إدارة المستخدمين والأدوار والمحتوى والإعدادات من لوحة التحكم.',
                                            textAlign: TextAlign.center,
                                            style: AppText.amiri(
                                              fontSize: 12,
                                              color: muted,
                                              height: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    required bool isDark,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppText.amiri(fontSize: 14),
      prefixIcon: Icon(icon, size: 20, color: AppColors.accent),
      suffixIcon: suffix,
      filled: true,
      fillColor: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : AppColors.surfaceAlt,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : AppColors.border,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}

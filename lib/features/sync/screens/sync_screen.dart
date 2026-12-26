import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/auth/auth_models.dart';
import '../../../core/auth/auth_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/sync/sync_client_provider.dart';
import '../../../core/sync/sync_providers.dart';

/// Optional cross-device sync settings + account session.
/// The app stays fully functional offline; sync only activates when a server
/// URL is configured and reachable.
class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key});

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  final _urlController = TextEditingController();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _urlLoaded = false;
  bool _urlSaving = false;
  bool _authBusy = false;
  bool _signupMode = false;
  bool _obscure = true;
  String? _authError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_urlLoaded) return;
    _urlLoaded = true;
    _loadUrl();
  }

  Future<void> _loadUrl() async {
    final client = ref.read(syncClientProvider);
    var url = await client.syncUrl();
    if (url.isEmpty) {
      final status = ref.read(syncProvider);
      url = status.url;
    }
    if (!mounted) return;
    _urlController.text = url;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    _displayNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveUrl() async {
    if (_urlSaving) return;
    setState(() => _urlSaving = true);
    try {
      await ref.read(syncProvider.notifier).setServerUrl(_urlController.text);
      if (!mounted) return;
      final status = ref.read(syncProvider);
      _toast(
        status.url.isEmpty
            ? 'تم تعطيل المزامنة (بدون عنوان خادم)'
            : (status.online
                ? 'تم حفظ العنوان والاتصال بالخادم'
                : 'تم حفظ العنوان، وسيتم الاتصال عند توفر الشبكة'),
      );
    } catch (_) {
      if (mounted) _toast('تعذر حفظ عنوان الخادم', error: true);
    } finally {
      if (mounted) setState(() => _urlSaving = false);
    }
  }

  Future<void> _submitAuth() async {
    if (_authBusy) return;
    setState(() {
      _authBusy = true;
      _authError = null;
    });
    try {
      final notifier = ref.read(authProvider.notifier);
      if (_signupMode) {
        await notifier.signup(
          username: _identifierController.text,
          password: _passwordController.text,
          displayName: _displayNameController.text,
          email: _emailController.text,
        );
        _toast('تم إنشاء الحساب وتسجيل الدخول');
      } else {
        await notifier.login(
          _identifierController.text,
          _passwordController.text,
        );
        _toast('تم تسجيل الدخول');
      }
      _passwordController.clear();
      await ref.read(syncProvider.notifier).syncNow();
    } on AuthException catch (e) {
      if (mounted) setState(() => _authError = e.message);
    } catch (_) {
      if (mounted) setState(() => _authError = 'تعذر إتمام العملية، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) _toast('تم تسجيل الخروج');
  }

  void _toast(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.amiri(fontSize: 14.5)),
        backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8);
    final surface = isDark ? const Color(0xFF132033) : Colors.white;
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFFE1E6EE);
    const gold = Color(0xFFB8922A);
    final status = ref.watch(syncProvider);
    final auth = ref.watch(authProvider);
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E3A5F) : const Color(0xFF1565A8),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const ResponsiveAppBarTitle(
          icon: Icons.sync_rounded,
          iconColor: Color(0xFFF1DBA8),
          title: 'المزامنة والحساب',
          fontSize: 20,
        ),
        actions: [
          IconButton(
            tooltip: 'مزامنة الآن',
            icon: status.syncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFF1DBA8),
                    ),
                  )
                : const Icon(Icons.refresh_rounded,
                    color: Color(0xFFF1DBA8)),
            onPressed:
                status.syncing ? null : () => ref.read(syncProvider.notifier).syncNow(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: Responsive.pageInsets(context, top: 14, bottom: 34),
            children: [
              _sectionCard(
                surface: surface,
                border: border,
                title: 'حالة المزامنة',
                icon: Icons.cloud_sync_rounded,
                accent: gold,
                text: text,
                muted: muted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _statusChip(
                          label: status.enabled
                              ? (status.online ? 'متصل' : 'غير متصل')
                              : 'معطلة (وضع محلي)',
                          color: status.enabled
                              ? (status.online
                                  ? Colors.green.shade600
                                  : Colors.orange.shade700)
                              : muted,
                          isDark: isDark,
                        ),
                        _statusChip(
                          label: 'تعديلات معلّقة: ${status.pendingOps}',
                          color: status.pendingOps > 0 ? gold : muted,
                          isDark: isDark,
                        ),
                        _statusChip(
                          label: 'النسخة: ${status.revision}',
                          color: muted,
                          isDark: isDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      status.lastSyncedAt == null
                          ? 'لم تتم مزامنة بعد. التطبيق يعمل بالكامل دون اتصال.'
                          : 'آخر مزامنة: ${_formatTime(status.lastSyncedAt!)}',
                      style: GoogleFonts.amiri(fontSize: 13, color: muted),
                    ),
                    if (status.error != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        status.error!,
                        style: GoogleFonts.amiri(
                          fontSize: 13,
                          color: Colors.redAccent.shade700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      'عنوان خادم المزامنة',
                      style: GoogleFonts.amiri(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _urlController,
                      enabled: !_urlSaving,
                      textDirection: TextDirection.ltr,
                      style: GoogleFonts.amiri(fontSize: 14, color: text),
                      decoration: const InputDecoration(
                        hintText: 'http://192.168.1.20:8080',
                        prefixIcon: Icon(Icons.dns_rounded),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'اتركه فارغاً لتعطيل المزامنة. على الويب يُستخدم عنوان الصفحة الحالي تلقائياً. '
                      'على الهواتف استخدم عنوان جهاز الخادم على نفس الشبكة (مثال: http://192.168.1.20:8080).',
                      style: GoogleFonts.amiri(
                        fontSize: 12,
                        color: muted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _urlSaving ? null : _saveUrl,
                          icon: const Icon(Icons.save_rounded, size: 18),
                          label: Text('حفظ العنوان',
                              style: GoogleFonts.amiri(
                                  fontWeight: FontWeight.bold)),
                        ),
                        OutlinedButton.icon(
                          onPressed: status.syncing
                              ? null
                              : () => ref.read(syncProvider.notifier).syncNow(),
                          icon: const Icon(Icons.sync_rounded, size: 18),
                          label: Text('مزامنة الآن',
                              style: GoogleFonts.amiri(
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _sectionCard(
                surface: surface,
                border: border,
                title: 'الحساب',
                icon: Icons.account_circle_rounded,
                accent: gold,
                text: text,
                muted: muted,
                child: user != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: gold.withValues(alpha: 0.16),
                                child: const Icon(Icons.person_rounded,
                                    color: gold),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.displayName,
                                      style: GoogleFonts.amiri(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: text,
                                      ),
                                    ),
                                    Text(
                                      '${user.username}'
                                      '${user.email.isNotEmpty ? ' · ${user.email}' : ''}',
                                      style: GoogleFonts.amiri(
                                          fontSize: 12.5, color: muted),
                                    ),
                                  ],
                                ),
                              ),
                              Chip(
                                label: Text(
                                  auth.currentRoleName,
                                  style: GoogleFonts.amiri(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'المستخدم الحالي وُثّق محلياً؛ المزامنة تستخدم رمز جلسة آمن على الخادم. '
                            'لتغيير الحساب سجّل الخروج ثم ادخل بحساب آخر.',
                            style: GoogleFonts.amiri(
                                fontSize: 12.5, color: muted, height: 1.5),
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: OutlinedButton.icon(
                              onPressed: _logout,
                              icon: const Icon(Icons.logout_rounded, size: 18),
                              label: Text('تسجيل الخروج',
                                  style: GoogleFonts.amiri(
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _signupMode
                                ? 'أنشئ حساباً جديداً لمزامنة المحتوى والصلاحيات عبر أجهزتك.'
                                : 'سجّل الدخول بحسابك لمزامنة المحتوى والتعديلات. '
                                    'التطبيق يعمل دون حساب أيضاً.',
                            style: GoogleFonts.amiri(
                                fontSize: 13, color: muted, height: 1.5),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _identifierController,
                            enabled: !_authBusy,
                            style: GoogleFonts.amiri(color: text),
                            decoration: InputDecoration(
                              labelText: _signupMode
                                  ? 'اسم المستخدم'
                                  : 'اسم المستخدم أو البريد',
                              prefixIcon:
                                  const Icon(Icons.person_outline_rounded),
                            ),
                          ),
                          if (_signupMode) ...[
                            const SizedBox(height: 10),
                            TextField(
                              controller: _displayNameController,
                              enabled: !_authBusy,
                              style: GoogleFonts.amiri(color: text),
                              decoration: const InputDecoration(
                                labelText: 'الاسم المعروض',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _emailController,
                              enabled: !_authBusy,
                              keyboardType: TextInputType.emailAddress,
                              style: GoogleFonts.amiri(color: text),
                              decoration: const InputDecoration(
                                labelText: 'البريد الإلكتروني',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          TextField(
                            controller: _passwordController,
                            enabled: !_authBusy,
                            obscureText: _obscure,
                            style: GoogleFonts.amiri(color: text),
                            onSubmitted: (_) => _submitAuth(),
                            decoration: InputDecoration(
                              labelText: 'كلمة المرور',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                                icon: Icon(_obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined),
                              ),
                            ),
                          ),
                          if (_authError != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _authError!,
                              style: GoogleFonts.amiri(
                                fontSize: 13,
                                color: Colors.redAccent.shade700,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _authBusy ? null : _submitAuth,
                                  icon: _authBusy
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.login_rounded,
                                          size: 18),
                                  label: Text(
                                    _signupMode
                                        ? 'إنشاء الحساب'
                                        : 'تسجيل الدخول',
                                    style: GoogleFonts.amiri(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: _authBusy
                                    ? null
                                    : () => setState(() {
                                          _signupMode = !_signupMode;
                                          _authError = null;
                                        }),
                                child: Text(
                                  _signupMode ? 'لديّ حساب' : 'حساب جديد',
                                  style: GoogleFonts.amiri(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          if (auth.settings.allowSignup == false)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'التسجيل الجديد متوقف حالياً من قِبل الإدارة.',
                                style: GoogleFonts.amiri(
                                    fontSize: 12, color: muted),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: isDark ? 0.12 : 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: gold.withValues(alpha: 0.35)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        color: Color(0xFFB8922A), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'المزامنة اختيارية بالكامل. كل الشاشات تعمل بدون إنترنت، '
                        'والتعديلات تُحفظ محلياً وتُرسل تلقائياً عند توفر الخادم. '
                        'الإدارة تتحكم في المحتوى والأيقونات والصلاحيات، وكل مستخدم يخصّص واجهته بشكل مستقل.',
                        style: GoogleFonts.amiri(
                            fontSize: 12.5, color: muted, height: 1.55),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final local = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  Widget _statusChip({
    required String label,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: GoogleFonts.amiri(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _sectionCard({
    required Color surface,
    required Color border,
    required String title,
    required IconData icon,
    required Color accent,
    required Color text,
    required Color muted,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.amiri(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

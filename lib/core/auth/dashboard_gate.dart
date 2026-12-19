import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import 'auth_models.dart';
import 'auth_providers.dart';
import 'permission_gate.dart';

/// Only the admin dashboard is protected by login. The regular app opens
/// directly without any authentication.
class DashboardGate extends ConsumerWidget {
  const DashboardGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    if (!auth.initialized) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8),
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFFB8922A)),
        ),
      );
    }

    if (auth.currentUser == null) {
      return const LoginScreen();
    }

    return const PermissionGate(
      permission: Permissions.dashboardView,
      child: AdminDashboardScreen(),
    );
  }
}

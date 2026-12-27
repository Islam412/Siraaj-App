import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import 'auth_models.dart';
import 'auth_providers.dart';
import 'permission_gate.dart';
import '../../../core/theme/app_palette.dart';

/// Only the admin dashboard is protected by login. The regular app opens
/// directly without any authentication.
///
/// The dashboard ALWAYS asks for credentials every time it is opened, even if
/// a previous session is still cached in memory/storage for background sync.
/// Access is then granted according to the account's role permissions.
class DashboardGate extends ConsumerStatefulWidget {
  const DashboardGate({super.key});

  @override
  ConsumerState<DashboardGate> createState() => _DashboardGateState();
}

class _DashboardGateState extends ConsumerState<DashboardGate> {
  bool _unlockedForThisVisit = false;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    if (!auth.initialized) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Scaffold(
        backgroundColor:
            isDark ? AppColors.background : AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }

    if (!_unlockedForThisVisit || auth.currentUser == null) {
      return LoginScreen(
        onLoggedIn: () {
          if (mounted) setState(() => _unlockedForThisVisit = true);
        },
      );
    }

    return PermissionGate(
      permission: Permissions.dashboardView,
      allow: (a) => a.canAccessDashboard,
      child: const AdminDashboardScreen(),
    );
  }
}

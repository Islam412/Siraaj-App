import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siraaj/core/auth/auth_providers.dart';
import 'package:siraaj/core/auth/auth_service.dart';
import 'package:siraaj/core/auth/dashboard_gate.dart';
import 'package:siraaj/features/contact/contact_screen.dart';

void main() {
  testWidgets('Contact screen shows developer info and links', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ContactScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('تواصل مع المطور'), findsOneWidget);
    expect(find.text('مهندس اسلام حمدى'), findsOneWidget);
    expect(find.text('islam.124.hamdy@gmail.com'), findsOneWidget);
    expect(find.text('01127782279'), findsNWidgets(2));
    expect(find.text('github.com/Islam412'), findsOneWidget);
    expect(find.text('islam-portfolio-phi.vercel.app'), findsOneWidget);
  });

  testWidgets('Dashboard always requires a fresh login even with cached session',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: DashboardGate()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ElevatedButton, 'دخول لوحة التحكم'),
        findsOneWidget);

    // Simulate a cached logged-in session (e.g. from an earlier visit).
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DashboardGate)),
    );
    await container.read(authProvider.notifier).login('super', 'super');
    await tester.pumpAndSettle();
    expect(container.read(authProvider).currentUser?.username, 'super');
    // Still locked: entering the dashboard must always ask for credentials.
    expect(find.widgetWithText(ElevatedButton, 'دخول لوحة التحكم'),
        findsOneWidget);

  });

  test('accounts without dashboard permission are rejected by gate logic',
      () async {
    SharedPreferences.setMockInitialValues({});
    final service = AuthService();
    final auth = AuthNotifier(service);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await auth.login('admin', 'admin123');
    await auth.createUser(
      username: 'viewer',
      password: 'secret1',
      displayName: 'Viewer',
      email: '',
      roleId: 'user',
    );
    await auth.logout();
    final user = await auth.login('viewer', 'secret1');
    expect(user, isNotNull);
    expect(auth.state.canAccessDashboard, isFalse);
    auth.dispose();
  });
}

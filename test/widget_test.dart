import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:siraaj/features/contact/contact_screen.dart';

void main() {
  testWidgets('Contact screen shows developer info and links', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ContactScreen(),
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
}

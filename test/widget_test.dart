// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rental_kamera/screens/login_screen.dart';

void main() {
  testWidgets(
    'Aplikasi rental kamera menampilkan halaman login',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );

      await tester.pump();

      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
}
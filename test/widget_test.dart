// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simple_quiz_app/main.dart';

void main() {
  testWidgets('Simple Quiz App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SimpleQuizApp());

    // Verify that our app shows the welcome message.
    expect(find.text('Welcome to Simple Quiz App!'), findsOneWidget);
    expect(find.text('Import Excel files to create quizzes\nand test your knowledge offline.'), findsOneWidget);

    // Tap the FAB and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that snackbar appears.
    expect(find.text('Import feature coming soon!'), findsOneWidget);
  });
}

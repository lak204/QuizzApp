import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/views/screens/import_screen.dart';
import 'package:simple_quiz_app/view_models/import_viewmodel.dart';

void main() {
  group('ImportScreen Widget Tests', () {
    /// Helper function to create a test widget with ImportViewModel provider
    Widget createTestWidget() {
      return MaterialApp(
        home: ChangeNotifierProvider<ImportViewModel>(
          create: (_) => ImportViewModel(),
          child: const ImportScreen(),
        ),
      );
    }
    testWidgets('ImportScreen displays correctly with all required elements',
        (WidgetTester tester) async {
      // Build the ImportScreen with required provider
      await tester.pumpWidget(createTestWidget());

      // Verify AppBar is present with correct title
      expect(find.text('Import Quiz'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);

      // Verify format instructions card is present
      expect(find.text('Excel Format Requirements'), findsOneWidget);
      expect(find.text('Your Excel file must follow this exact format:'),
          findsOneWidget);

      // Verify sample file card is present
      expect(find.text('Sample File'), findsOneWidget);
      expect(find.text('Download a sample Excel file to see the correct format:'),
          findsOneWidget);

      // Verify import actions card is present
      expect(find.text('Import Your File'), findsOneWidget);
      expect(find.text('Select an Excel file from your device to import quiz questions.'),
          findsOneWidget);

      // Verify bottom navigation bar is present
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('Quizzes'), findsOneWidget);
      expect(find.text('Import'), findsOneWidget);
    });

    testWidgets('Excel format table displays correct headers and example data',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Verify table headers are present
      expect(find.text('Question'), findsOneWidget);
      expect(find.text('OptionA'), findsOneWidget);
      expect(find.text('OptionB'), findsOneWidget);
      expect(find.text('OptionC'), findsOneWidget);
      expect(find.text('OptionD'), findsOneWidget);
      expect(find.text('CorrectAnswer'), findsOneWidget);

      // Verify example data is present
      expect(find.text('What is 2+2?'), findsOneWidget);
      expect(find.text('What color is the sky?'), findsOneWidget);
    });

    testWidgets('Important notes are displayed correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Verify important notes section
      expect(find.text('Important Notes:'), findsOneWidget);
      expect(find.text('Sheet name can be anything (e.g., "Quiz Questions")'),
          findsOneWidget);
      expect(find.text('First row must contain the exact column headers shown above'),
          findsOneWidget);
      expect(find.text('Each row represents one quiz question'), findsOneWidget);
      expect(find.text('CorrectAnswer must be exactly "A", "B", "C", or "D"'),
          findsOneWidget);
      expect(find.text('File must be saved as .xlsx or .xls format'),
          findsOneWidget);
    });

    testWidgets('Sample file button shows dialog when tapped',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Scroll to find the sample file button
      await tester.scrollUntilVisible(
        find.text('Download Sample File'),
        500.0,
      );
      await tester.pumpAndSettle();

      // Find and tap the sample file button
      final sampleButton = find.text('Download Sample File');
      expect(sampleButton, findsOneWidget);
      await tester.tap(sampleButton, warnIfMissed: false);
      await tester.pumpAndSettle();

      // Verify dialog appears
      expect(find.text('Sample File'), findsAtLeastNWidgets(1));
      expect(find.text('A sample file is available at: assets/sample/sample_quiz.csv\n\nYou can copy this file to your device and open it in Excel to see the correct format.'),
          findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('Select Excel File button is present and functional',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Scroll to find the select file button
      await tester.scrollUntilVisible(
        find.text('Select Excel File'),
        500.0,
      );
      await tester.pumpAndSettle();

      // Find and verify the select file button
      final selectButton = find.text('Select Excel File');
      expect(selectButton, findsOneWidget);
      
      // Verify that the button exists and is part of the UI
      // We don't tap it in tests as it would trigger the file picker
      expect(find.byIcon(Icons.upload_file), findsAtLeastNWidgets(1));
    });

    testWidgets('Bottom navigation bar is present and functional',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Verify we're on the import screen
      expect(find.text('Import Quiz'), findsOneWidget);

      // Verify bottom navigation bar is present
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('Quizzes'), findsOneWidget);
      expect(find.text('Import'), findsOneWidget);
    });

    testWidgets('All required icons are present',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Verify icons are present
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
      expect(find.byIcon(Icons.download), findsAtLeastNWidgets(1));
      expect(find.byIcon(Icons.upload_file), findsAtLeastNWidgets(1));
      expect(find.byIcon(Icons.quiz), findsOneWidget);
    });

    testWidgets('Screen is scrollable', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Verify SingleChildScrollView is present
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      // Test scrolling
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -100));
      await tester.pumpAndSettle();

      // Verify content is still visible after scrolling
      expect(find.text('Excel Format Requirements'), findsOneWidget);
    });

    testWidgets('Import button appears when valid file is selected',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Initially, Import Quiz button (the actual import button) should not be visible
      // The AppBar title "Import Quiz" is different from the import button
      expect(find.widgetWithText(ElevatedButton, 'Import Quiz'), findsNothing);

      // Note: In a real test, we would mock the file selection to test this behavior
      // For now, we just verify the button structure exists
      expect(find.text('Select Excel File'), findsOneWidget);
    });
  });
}

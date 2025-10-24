import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/views/screens/quiz/create_quiz_screen.dart';
import 'package:simple_quiz_app/view_models/quiz/create_quiz_viewmodel.dart';

void main() {
  group('CreateQuizScreen', () {
    late CreateQuizViewModel viewModel;

    setUp(() {
      viewModel = CreateQuizViewModel();
    });

    tearDown(() {
      viewModel.dispose();
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: ChangeNotifierProvider<CreateQuizViewModel>(
          create: (_) => viewModel,
          child: const CreateQuizScreen(),
        ),
      );
    }

    testWidgets('should display create quiz screen with all required elements', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Check if the screen title is displayed
      expect(find.text('Create Quiz'), findsOneWidget);
      
      // Check if the save button is present
      expect(find.text('Save'), findsOneWidget);
      
      // Check if quiz information section is present
      expect(find.text('Quiz Information'), findsOneWidget);
      
      // Check if questions section is present
      expect(find.text('Questions (1)'), findsOneWidget);
      
      // Check if form fields are present
      expect(find.byType(TextFormField), findsWidgets);
      expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2)); // Category and Difficulty
    });

    testWidgets('should display form fields correctly', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Check for title field
      expect(find.text('Quiz Title *'), findsOneWidget);
      
      // Check for description field
      expect(find.text('Description (Optional)'), findsOneWidget);
      
      // Check for category dropdown
      expect(find.text('Category *'), findsOneWidget);
      
      // Check for difficulty dropdown
      expect(find.text('Difficulty *'), findsOneWidget);
    });

    testWidgets('should add question when add question button is pressed', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Initially should have 1 question
      expect(find.text('Questions (1)'), findsOneWidget);
      
      // Tap add question button
      await tester.tap(find.text('Add Question'));
      await tester.pump();
      
      // Should now have 2 questions
      expect(find.text('Questions (2)'), findsOneWidget);
    });

    testWidgets('should display question form correctly', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Check if question form elements are present
      expect(find.text('Question 1'), findsOneWidget);
      expect(find.text('Question Text *'), findsOneWidget);
      expect(find.text('Answer Options *'), findsOneWidget);
      expect(find.text('Correct Answer *'), findsOneWidget);
      
      // Check for answer option fields
      expect(find.text('Option A'), findsOneWidget);
      expect(find.text('Option B'), findsOneWidget);
      expect(find.text('Option C'), findsOneWidget);
      expect(find.text('Option D'), findsOneWidget);
    });

    testWidgets('should display correct answer selector', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Check if correct answer selector is present
      expect(find.text('Select the correct answer:'), findsOneWidget);
      
      // Check if choice chips are present
      expect(find.byType(ChoiceChip), findsNWidgets(4)); // A, B, C, D
    });

    testWidgets('should show loading state when saving', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Fill in required fields
      await tester.enterText(find.byType(TextFormField).first, 'Test Quiz');
      
      // Set category
      await tester.tap(find.text('Category *'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Math'));
      await tester.pumpAndSettle();
      
      // Set difficulty
      await tester.tap(find.text('Difficulty *'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Easy'));
      await tester.pumpAndSettle();
      
      // Fill question data
      await tester.enterText(find.text('Question Text *'), 'What is 2+2?');
      await tester.enterText(find.text('Option A'), '2');
      await tester.enterText(find.text('Option B'), '3');
      await tester.enterText(find.text('Option C'), '4');
      await tester.enterText(find.text('Option D'), '5');
      
      // Select correct answer
      await tester.tap(find.text('C'));
      await tester.pump();
      
      // Tap save button
      await tester.tap(find.text('Save'));
      await tester.pump();
      
      // Should show loading indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display validation errors', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Try to save without filling required fields
      await tester.tap(find.text('Save'));
      await tester.pump();
      
      // Should show validation errors
      expect(find.text('Quiz title is required'), findsOneWidget);
      expect(find.text('Please select a category'), findsOneWidget);
      expect(find.text('Please select a difficulty level'), findsOneWidget);
    });

    testWidgets('should remove question when remove button is pressed', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Add a second question
      await tester.tap(find.text('Add Question'));
      await tester.pump();
      
      // Should have 2 questions now
      expect(find.text('Questions (2)'), findsOneWidget);
      
      // Remove the first question
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pump();
      
      // Should have 1 question now
      expect(find.text('Questions (1)'), findsOneWidget);
    });

    testWidgets('should not remove the last question', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Should have 1 question initially
      expect(find.text('Questions (1)'), findsOneWidget);
      
      // Try to remove the only question (if delete button exists)
      final deleteButtons = find.byIcon(Icons.delete_outline);
      if (deleteButtons.evaluate().isNotEmpty) {
        await tester.tap(deleteButtons.first);
        await tester.pump();
      }
      
      // Should still have 1 question
      expect(find.text('Questions (1)'), findsOneWidget);
    });

    testWidgets('should display success message after successful save', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Simulate successful save by setting success message directly
      viewModel.setSuccessMessage('Quiz created successfully!');
      await tester.pump();
      
      // Should show success message
      expect(find.text('Quiz created successfully!'), findsOneWidget);
    });
  });
}

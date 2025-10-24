import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/views/widgets/quiz/question_form.dart';
import 'package:simple_quiz_app/view_models/quiz/create_quiz_viewmodel.dart';

void main() {
  group('QuestionForm', () {
    late QuestionFormData questionData;
    late QuestionForm questionForm;

    setUp(() {
      questionData = QuestionFormData();
      questionForm = QuestionForm(
        questionIndex: 0,
        questionData: questionData,
        onQuestionTextChanged: (text) => questionData.questionText = text,
        onAnswerOptionChanged: (option, text) {
          switch (option.toUpperCase()) {
            case 'A':
              questionData.optionA = text;
              break;
            case 'B':
              questionData.optionB = text;
              break;
            case 'C':
              questionData.optionC = text;
              break;
            case 'D':
              questionData.optionD = text;
              break;
          }
        },
        onCorrectAnswerChanged: (answer) => questionData.correctAnswer = answer,
        onRemove: () {},
      );
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: Scaffold(
          body: questionForm,
        ),
      );
    }

    testWidgets('should display question form with all required elements', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Check if question header is displayed
      expect(find.text('Question 1'), findsOneWidget);
      
      // Check if question text field is present
      expect(find.text('Question Text *'), findsOneWidget);
      
      // Check if answer options section is present
      expect(find.text('Answer Options *'), findsOneWidget);
      
      // Check if correct answer section is present
      expect(find.text('Correct Answer *'), findsOneWidget);
    });

    testWidgets('should display all answer option fields', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Check for all option fields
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

    testWidgets('should display remove button when onRemove is provided', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Check if remove button is present
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('should not display remove button when onRemove is null', (WidgetTester tester) async {
      final questionFormWithoutRemove = QuestionForm(
        questionIndex: 0,
        questionData: questionData,
        onQuestionTextChanged: (text) => questionData.questionText = text,
        onAnswerOptionChanged: (option, text) {},
        onCorrectAnswerChanged: (answer) => questionData.correctAnswer = answer,
        onRemove: null,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: questionFormWithoutRemove,
        ),
      ));

      // Check if remove button is not present
      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('should update question text when text field is changed', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Enter text in question field
      await tester.enterText(find.text('Question Text *'), 'What is 2+2?');
      
      // Check if the text was updated
      expect(questionData.questionText, 'What is 2+2?');
    });

    testWidgets('should update answer options when text fields are changed', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Enter text in option fields
      await tester.enterText(find.text('Option A'), '2');
      await tester.enterText(find.text('Option B'), '3');
      await tester.enterText(find.text('Option C'), '4');
      await tester.enterText(find.text('Option D'), '5');
      
      // Check if the options were updated
      expect(questionData.optionA, '2');
      expect(questionData.optionB, '3');
      expect(questionData.optionC, '4');
      expect(questionData.optionD, '5');
    });

    testWidgets('should update correct answer when choice chip is selected', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Select option C
      await tester.tap(find.text('C'));
      await tester.pump();
      
      // Check if the correct answer was updated
      expect(questionData.correctAnswer, 'C');
    });

    testWidgets('should display validation error when provided', (WidgetTester tester) async {
      const validationError = 'This field is required';
      
      final questionFormWithError = QuestionForm(
        questionIndex: 0,
        questionData: questionData,
        onQuestionTextChanged: (text) => questionData.questionText = text,
        onAnswerOptionChanged: (option, text) {},
        onCorrectAnswerChanged: (answer) => questionData.correctAnswer = answer,
        onRemove: () {},
        validationError: validationError,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: questionFormWithError,
        ),
      ));

      // Check if validation error is displayed
      expect(find.text(validationError), findsOneWidget);
    });

    testWidgets('should validate question text field', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Try to submit form without entering question text
      await tester.tap(find.text('Question Text *'));
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      
      // Should show validation error
      expect(find.text('Question text is required'), findsOneWidget);
    });

    testWidgets('should validate answer option fields', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Try to submit form without entering option text
      await tester.tap(find.text('Option A'));
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      
      // Should show validation error
      expect(find.text('Option A is required'), findsOneWidget);
    });

    testWidgets('should display option labels correctly', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Check if option labels are displayed correctly
      expect(find.text('Option A'), findsOneWidget);
      expect(find.text('Option B'), findsOneWidget);
      expect(find.text('Option C'), findsOneWidget);
      expect(find.text('Option D'), findsOneWidget);
    });

    testWidgets('should display question number correctly', (WidgetTester tester) async {
      final questionFormWithIndex = QuestionForm(
        questionIndex: 2, // Third question
        questionData: questionData,
        onQuestionTextChanged: (text) => questionData.questionText = text,
        onAnswerOptionChanged: (option, text) {},
        onCorrectAnswerChanged: (answer) => questionData.correctAnswer = answer,
        onRemove: () {},
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: questionFormWithIndex,
        ),
      ));

      // Check if question number is displayed correctly
      expect(find.text('Question 3'), findsOneWidget);
    });
  });
}

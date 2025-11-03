import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/views/screens/quiz_session_screen.dart';
import 'package:simple_quiz_app/view_models/quiz_session_viewmodel.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import '../mocks/mock_quiz_repository.dart';

void main() {
  group('Quiz Session Integration Tests', () {
    late MockQuizRepository mockRepository;
    late QuizSessionViewModel viewModel; 
    late Quiz testQuiz;
    late List<Question> testQuestions;

    setUp(() {
      mockRepository = MockQuizRepository();
      viewModel = QuizSessionViewModel(repository: mockRepository);
      
      testQuiz = Quiz(
        id: 1,
        title: 'Integration Test Quiz',
        importedAt: DateTime.now(),
        questionCount: 3,
      );
      
      testQuestions = [
        const Question(
          id: 1,
          quizId: 1,
          questionText: 'What is 2 + 2?',
          optionA: '3',
          optionB: '4',
          optionC: '5',
          optionD: '6',
          correctAnswer: 'B',
        ),
        const Question(
          id: 2,
          quizId: 1,
          questionText: 'What is the capital of France?',
          optionA: 'London',
          optionB: 'Berlin',
          optionC: 'Paris',
          optionD: 'Madrid',
          correctAnswer: 'C',
        ),
        const Question(
          id: 3,
          quizId: 1,
          questionText: 'What color is the sky?',
          optionA: 'Red',
          optionB: 'Green',
          optionC: 'Blue',
          optionD: 'Yellow',
          correctAnswer: 'C',
        ),
      ];
      
      mockRepository.addQuiz(testQuiz);
      mockRepository.addQuestions(testQuestions);
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => viewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
    }

    testWidgets('should complete full quiz workflow from start to finish', (WidgetTester tester) async {
      // Initialize quiz
      await viewModel.initializeQuiz(1);
      
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify initial state
      expect(find.text('Integration Test Quiz'), findsOneWidget);
      expect(find.text('Question 1 / 3'), findsOneWidget);
      expect(find.text('What is 2 + 2?'), findsOneWidget);

      // Answer first question correctly
      final optionB1 = find.text('4');
      await tester.tap(optionB1);
      await tester.pump();

      // Verify answer is selected
      expect(viewModel.selectedAnswer, equals('B'));
      expect(viewModel.isCurrentQuestionAnswered, isTrue);

      // Move to next question
      final nextButton1 = find.text('Next');
      await tester.tap(nextButton1);
      await tester.pump();

      // Verify second question is displayed
      expect(find.text('Question 2 / 3'), findsOneWidget);
      expect(find.text('What is the capital of France?'), findsOneWidget);
      expect(viewModel.selectedAnswer, isNull); // Reset for new question

      // Answer second question correctly
      final optionC2 = find.text('Paris');
      await tester.tap(optionC2);
      await tester.pump();

      // Move to third question
      final nextButton2 = find.text('Next');
      await tester.tap(nextButton2);
      await tester.pump();

      // Verify third question is displayed
      expect(find.text('Question 3 / 3'), findsOneWidget);
      expect(find.text('What color is the sky?'), findsOneWidget);

      // Answer third question correctly
      final optionC3 = find.text('Blue');
      await tester.tap(optionC3);
      await tester.pump();

      // Verify Finish Quiz button is shown
      expect(find.text('Finish Quiz'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);

      // Complete the quiz
      final finishButton = find.text('Finish Quiz');
      await tester.tap(finishButton);
      await tester.pump();

      // Verify results view is shown
      expect(find.text('Quiz Complete!'), findsOneWidget);
      expect(find.text('3 / 3'), findsOneWidget);
      expect(find.text('100.0%'), findsOneWidget);
      expect(find.text('Excellent work! 🎉'), findsOneWidget);

      // Verify all answers were tracked correctly
      expect(viewModel.userAnswers.length, equals(3));
      expect(viewModel.userAnswers[0], equals('B'));
      expect(viewModel.userAnswers[1], equals('C'));
      expect(viewModel.userAnswers[2], equals('C'));

      // Verify score calculation
      expect(viewModel.calculateScore(), equals(3));
      expect(viewModel.getScorePercentage(), equals(100.0));
    });

    testWidgets('should handle mixed correct and incorrect answers', (WidgetTester tester) async {
      await viewModel.initializeQuiz(1);
      
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Answer first question correctly
      final optionB1 = find.text('4');
      await tester.tap(optionB1);
      await tester.pump();

      final nextButton1 = find.text('Next');
      await tester.tap(nextButton1);
      await tester.pump();

      // Answer second question incorrectly
      final optionA2 = find.text('London');
      await tester.tap(optionA2);
      await tester.pump();

      final nextButton2 = find.text('Next');
      await tester.tap(nextButton2);
      await tester.pump();

      // Answer third question correctly
      final optionC3 = find.text('Blue');
      await tester.tap(optionC3);
      await tester.pump();

      // Complete the quiz
      final finishButton = find.text('Finish Quiz');
      await tester.tap(finishButton);
      await tester.pump();

      // Verify results show partial score
      expect(find.text('2 / 3'), findsOneWidget);
      expect(find.text('66.7%'), findsOneWidget);
      expect(find.text('Not bad, keep practicing! 💪'), findsOneWidget);

      // Verify score calculation
      expect(viewModel.calculateScore(), equals(2));
      expect(viewModel.getScorePercentage(), closeTo(66.7, 0.1));
    });

    testWidgets('should allow navigation back and forth between questions', (WidgetTester tester) async {
      await viewModel.initializeQuiz(1);
      
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Answer first question
      final optionB1 = find.text('4');
      await tester.tap(optionB1);
      await tester.pump();

      // Move to second question
      final nextButton1 = find.text('Next');
      await tester.tap(nextButton1);
      await tester.pump();

      // Answer second question
      final optionC2 = find.text('Paris');
      await tester.tap(optionC2);
      await tester.pump();

      // Move to third question
      final nextButton2 = find.text('Next');
      await tester.tap(nextButton2);
      await tester.pump();

      // Answer third question
      final optionC3 = find.text('Blue');
      await tester.tap(optionC3);
      await tester.pump();

      // Go back to second question
      final previousButton1 = find.text('Previous');
      await tester.tap(previousButton1);
      await tester.pump();

      // Verify second question is displayed with previous answer
      expect(find.text('Question 2 / 3'), findsOneWidget);
      expect(find.text('What is the capital of France?'), findsOneWidget);
      expect(viewModel.selectedAnswer, equals('C'));

      // Go back to first question
      final previousButton2 = find.text('Previous');
      await tester.tap(previousButton2);
      await tester.pump();

      // Verify first question is displayed with previous answer
      expect(find.text('Question 1 / 3'), findsOneWidget);
      expect(find.text('What is 2 + 2?'), findsOneWidget);
      expect(viewModel.selectedAnswer, equals('B'));

      // Change answer on first question
      final optionA1 = find.text('3');
      await tester.tap(optionA1);
      await tester.pump();

      // Verify answer was updated
      expect(viewModel.selectedAnswer, equals('A'));
      expect(viewModel.userAnswers[0], equals('A'));

      // Move forward to complete quiz
      final nextButton3 = find.text('Next');
      await tester.tap(nextButton3);
      await tester.pump();

      final nextButton4 = find.text('Next');
      await tester.tap(nextButton4);
      await tester.pump();

      final finishButton = find.text('Finish Quiz');
      await tester.tap(finishButton);
      await tester.pump();

      // Verify final score reflects the changed answer
      expect(find.text('2 / 3'), findsOneWidget); // One wrong answer now
    });

    testWidgets('should handle retry quiz functionality', (WidgetTester tester) async {
      await viewModel.initializeQuiz(1);
      
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Complete the quiz with some wrong answers
      final optionA1 = find.text('3'); // Wrong
      await tester.tap(optionA1);
      await tester.pump();

      final nextButton1 = find.text('Next');
      await tester.tap(nextButton1);
      await tester.pump();

      final optionA2 = find.text('London'); // Wrong
      await tester.tap(optionA2);
      await tester.pump();

      final nextButton2 = find.text('Next');
      await tester.tap(nextButton2);
      await tester.pump();

      final optionC3 = find.text('Blue'); // Correct
      await tester.tap(optionC3);
      await tester.pump();

      final finishButton = find.text('Finish Quiz');
      await tester.tap(finishButton);
      await tester.pump();

      // Verify poor score
      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('33.3%'), findsOneWidget);

      // Test retry functionality through ViewModel directly
      viewModel.retryQuiz();

      // Verify we're back to first question
      expect(viewModel.currentQuestionIndex, equals(0));
      expect(viewModel.selectedAnswer, isNull);
      expect(viewModel.userAnswers.length, equals(0));
      expect(viewModel.isQuizCompleted, isFalse);
    });

    testWidgets('should handle single question quiz workflow', (WidgetTester tester) async {
      // Create single question quiz
      final singleQuiz = Quiz(
        id: 2,
        title: 'Single Question Quiz',
        importedAt: DateTime.now(),
        questionCount: 1,
      );
      
      const singleQuestion = Question(
        id: 2,
        quizId: 2,
        questionText: 'What is 1 + 1?',
        optionA: '1',
        optionB: '2',
        optionC: '3',
        optionD: '4',
        correctAnswer: 'B',
      );
      
      mockRepository.addQuiz(singleQuiz);
      mockRepository.addQuestions([singleQuestion]);
      
      final singleViewModel = QuizSessionViewModel(repository: mockRepository);
      await singleViewModel.initializeQuiz(2);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => singleViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify single question is displayed
      expect(find.text('Single Question Quiz'), findsOneWidget);
      expect(find.text('Question 1 / 1'), findsOneWidget);
      expect(find.text('What is 1 + 1?'), findsOneWidget);

      // Verify no Next button, only Finish Quiz button
      expect(find.text('Next'), findsNothing);
      expect(find.text('Finish Quiz'), findsOneWidget);

      // Answer the question
      final optionB = find.text('2');
      await tester.tap(optionB);
      await tester.pump();

      // Complete the quiz
      final finishButton = find.text('Finish Quiz');
      await tester.tap(finishButton);
      await tester.pump();

      // Verify results
      expect(find.text('Quiz Complete!'), findsOneWidget);
      expect(find.text('1 / 1'), findsOneWidget);
      expect(find.text('100.0%'), findsOneWidget);
    });

    testWidgets('should handle answer selection and deselection', (WidgetTester tester) async {
      await viewModel.initializeQuiz(1);
      
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Select first answer
      final optionA = find.text('3');
      await tester.tap(optionA);
      await tester.pump();

      expect(viewModel.selectedAnswer, equals('A'));

      // Change to different answer
      final optionB = find.text('4');
      await tester.tap(optionB);
      await tester.pump();

      expect(viewModel.selectedAnswer, equals('B'));
      expect(viewModel.userAnswers[0], equals('B'));

      // Change to another answer
      final optionC = find.text('5');
      await tester.tap(optionC);
      await tester.pump();

      expect(viewModel.selectedAnswer, equals('C'));
      expect(viewModel.userAnswers[0], equals('C'));

      // Complete the quiz
      final nextButton = find.text('Next');
      await tester.tap(nextButton);
      await tester.pump();

      final optionC2 = find.text('Paris');
      await tester.tap(optionC2);
      await tester.pump();

      final nextButton2 = find.text('Next');
      await tester.tap(nextButton2);
      await tester.pump();

      final optionC3 = find.text('Blue');
      await tester.tap(optionC3);
      await tester.pump();

      final finishButton = find.text('Finish Quiz');
      await tester.tap(finishButton);
      await tester.pump();

      // Verify final score (2 correct out of 3)
      expect(find.text('2 / 3'), findsOneWidget);
    });
  });
}

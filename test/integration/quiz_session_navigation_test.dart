import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/views/screens/quiz_session_screen.dart';
import 'package:simple_quiz_app/view_models/quiz_session_viewmodel.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';

// Mock repository for integration testing
class MockQuizRepository implements QuizRepository {
  final List<Quiz> _quizzes = [];
  final List<Question> _questions = [];
  bool _shouldThrowError = false;

  void setShouldThrowError(bool shouldThrow) {
    _shouldThrowError = shouldThrow;
  }

  void addQuiz(Quiz quiz) {
    _quizzes.add(quiz);
  }

  void addQuestions(List<Question> questions) {
    _questions.addAll(questions);
  }

  @override
  Future<Quiz> saveQuiz(Quiz quiz, List<Question> questions) async {
    if (_shouldThrowError) throw Exception('Database error');
    _quizzes.add(quiz);
    _questions.addAll(questions);
    return quiz;
  }

  @override
  Future<List<Quiz>> getAllQuizzes() async {
    if (_shouldThrowError) throw Exception('Database error');
    return List.from(_quizzes);
  }

  @override
  Future<Quiz?> getQuizById(int id) async {
    if (_shouldThrowError) throw Exception('Database error');
    try {
      return _quizzes.firstWhere((quiz) => quiz.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Question>> getQuestionsByQuizId(int quizId) async {
    if (_shouldThrowError) throw Exception('Database error');
    return _questions.where((question) => question.quizId == quizId).toList();
  }

  @override
  Future<void> deleteQuiz(int quizId) async {
    if (_shouldThrowError) throw Exception('Database error');
    _quizzes.removeWhere((quiz) => quiz.id == quizId);
    _questions.removeWhere((question) => question.quizId == quizId);
  }

  @override
  Future<void> updateQuiz(Quiz quiz) async {
    if (_shouldThrowError) throw Exception('Database error');
    final index = _quizzes.indexWhere((q) => q.id == quiz.id);
    if (index != -1) {
      _quizzes[index] = quiz;
    }
  }

  @override
  Future<void> updateQuizWithQuestions(Quiz quiz, List<Question> questions) async {
    if (_shouldThrowError) throw Exception('Database error');
    await updateQuiz(quiz);
    _questions.removeWhere((q) => q.quizId == quiz.id);
    _questions.addAll(questions);
  }

  @override
  Future<int> getQuizCount() async {
    if (_shouldThrowError) throw Exception('Database error');
    return _quizzes.length;
  }

  @override
  Future<int> getTotalQuestionCount() async {
    if (_shouldThrowError) throw Exception('Database error');
    return _questions.length;
  }

  @override
  Future<List<Quiz>> getUserQuizzes(String userId) async => _quizzes.where((quiz) => quiz.creatorId == userId).toList();

  @override
  Future<List<Quiz>> getPublicQuizzes() async => _quizzes.where((quiz) => quiz.isPublic).toList();

  @override
  Future<QuizSession> saveQuizSession(QuizSession session) async => session;

  @override
  Future<List<QuizSession>> getRecentQuizSessions(String userId, {int limit = 10}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getRecentQuizSessionsWithDetails(String userId, {int limit = 10}) async => [];

  @override
  Future<void> updateQuizSessionProgress(int sessionId, int currentQuestionIndex, Map<int, String> userAnswers) async {}
  
  @override
  Future<QuizSession?> getQuizSessionById(int sessionId) async => null;
  
  @override
  Future<QuizSession?> getActiveQuizSession(int quizId, String userId) async => null;
  
  @override
  Future<List<QuizSession>> getActiveSessions(String userId) async => [];
  
  @override
  Future<void> deleteQuizSession(int sessionId) async {}

  @override
  Future<List<Quiz>> searchQuizzes(String keyword) async {
    final lower = keyword.toLowerCase();
    return _quizzes.where((q) => q.title.toLowerCase().contains(lower)).toList();
  }
}

void main() {
  group('Quiz Session Navigation Integration Tests', () {
    late MockQuizRepository mockRepository;
    late Quiz testQuiz;
    late List<Question> testQuestions;

    setUp(() {
      mockRepository = MockQuizRepository();
      
      testQuiz = Quiz(
        id: 1,
        title: 'Test Quiz for Navigation',
        importedAt: DateTime.now(),
        questionCount: 2,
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
      ];
      
      mockRepository.addQuiz(testQuiz);
      mockRepository.addQuestions(testQuestions);
    });

    testWidgets('should initialize QuizSessionViewModel with correct quiz ID from navigation', (WidgetTester tester) async {
      // Test that QuizSessionViewModel can be initialized with a quiz ID
      // This simulates the navigation from QuizListScreen
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      
      // Initialize with quiz ID (simulating navigation parameter)
      await quizSessionViewModel.initializeQuiz(1);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify quiz session screen is displayed with correct data
      expect(find.text('Test Quiz for Navigation'), findsOneWidget);
      expect(find.text('Question 1 / 2'), findsOneWidget);
      expect(find.text('What is 2 + 2?'), findsOneWidget);
    });

    testWidgets('should initialize QuizSessionViewModel with correct quiz ID', (WidgetTester tester) async {
      // Create QuizSessionScreen directly with quiz ID
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      await quizSessionViewModel.initializeQuiz(1);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify quiz session screen is displayed with correct data
      expect(find.text('Test Quiz for Navigation'), findsOneWidget);
      expect(find.text('Question 1 / 2'), findsOneWidget);
      expect(find.text('What is 2 + 2?'), findsOneWidget);
    });

    testWidgets('should handle loading state during quiz initialization', (WidgetTester tester) async {
      // Test that the ViewModel properly manages loading state
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      
      // Initially not loading
      expect(quizSessionViewModel.isLoading, isFalse);
      
      // Start initialization
      final initFuture = quizSessionViewModel.initializeQuiz(1);
      
      // Should be loading now
      expect(quizSessionViewModel.isLoading, isTrue);
      
      // Wait for completion
      await initFuture;
      
      // Should not be loading anymore
      expect(quizSessionViewModel.isLoading, isFalse);
      expect(quizSessionViewModel.quiz, isNotNull);
      expect(quizSessionViewModel.questions, isNotEmpty);
    });

    testWidgets('should display error message when quiz not found', (WidgetTester tester) async {
      // Create QuizSessionViewModel with non-existent quiz
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      await quizSessionViewModel.initializeQuiz(999); // Non-existent quiz ID
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify error message is displayed
      expect(find.text('Error Loading Quiz'), findsOneWidget);
      expect(find.text('Quiz not found'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('should display error message when no questions found', (WidgetTester tester) async {
      // Create quiz without questions
      final emptyQuiz = Quiz(
        id: 2,
        title: 'Empty Quiz',
        importedAt: DateTime.now(),
        questionCount: 0,
      );
      mockRepository.addQuiz(emptyQuiz);
      
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      await quizSessionViewModel.initializeQuiz(2);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify error message is displayed
      expect(find.text('Error Loading Quiz'), findsOneWidget);
      expect(find.text('No questions found for this quiz'), findsOneWidget);
    });

    testWidgets('should display first question and answer choices correctly', (WidgetTester tester) async {
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      await quizSessionViewModel.initializeQuiz(1);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify quiz title in app bar
      expect(find.text('Test Quiz for Navigation'), findsOneWidget);
      expect(find.text('Question 1 / 2'), findsOneWidget);

      // Verify first question is displayed
      expect(find.text('What is 2 + 2?'), findsOneWidget);

      // Verify answer choices are displayed
      expect(find.text('A'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
    });

    testWidgets('should display question counter correctly', (WidgetTester tester) async {
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      await quizSessionViewModel.initializeQuiz(1);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify initial question counter
      expect(find.text('Question 1 / 2'), findsOneWidget);

      // Answer first question and move to next
      final optionB = find.text('4');
      await tester.tap(optionB);
      await tester.pump();

      final nextButton = find.text('Next');
      await tester.tap(nextButton);
      await tester.pump();

      // Verify updated question counter
      expect(find.text('Question 2 / 2'), findsOneWidget);
    });

    testWidgets('should handle database error gracefully', (WidgetTester tester) async {
      // Set repository to throw error
      mockRepository.setShouldThrowError(true);
      
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      await quizSessionViewModel.initializeQuiz(1);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify error message is displayed
      expect(find.text('Error Loading Quiz'), findsOneWidget);
      expect(find.text('Failed to load quiz: Exception: Database error'), findsOneWidget);
    });

    testWidgets('should have back button in app bar for navigation', (WidgetTester tester) async {
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      await quizSessionViewModel.initializeQuiz(1);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify back button exists (there might be multiple arrow_back icons)
      expect(find.byIcon(Icons.arrow_back), findsWidgets);
    });

    testWidgets('should display answer option buttons as interactive elements', (WidgetTester tester) async {
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      await quizSessionViewModel.initializeQuiz(1);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify answer option buttons are interactive
      final optionA = find.text('3');
      await tester.tap(optionA);
      await tester.pump();

      // Verify answer was selected
      expect(quizSessionViewModel.selectedAnswer, equals('A'));
    });

    testWidgets('should handle single question quiz correctly', (WidgetTester tester) async {
      // Create single question quiz
      final singleQuiz = Quiz(
        id: 3,
        title: 'Single Question Quiz',
        importedAt: DateTime.now(),
        questionCount: 1,
      );
      
      const singleQuestion = Question(
        id: 3,
        quizId: 3,
        questionText: 'What is 1 + 1?',
        optionA: '1',
        optionB: '2',
        optionC: '3',
        optionD: '4',
        correctAnswer: 'B',
      );
      
      mockRepository.addQuiz(singleQuiz);
      mockRepository.addQuestions([singleQuestion]);
      
      final quizSessionViewModel = QuizSessionViewModel(repository: mockRepository);
      await quizSessionViewModel.initializeQuiz(3);
      
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<QuizSessionViewModel>(
            create: (_) => quizSessionViewModel,
            child: const QuizSessionScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify single question is displayed correctly
      expect(find.text('Single Question Quiz'), findsOneWidget);
      expect(find.text('Question 1 / 1'), findsOneWidget);
      expect(find.text('What is 1 + 1?'), findsOneWidget);
    });
  });
}

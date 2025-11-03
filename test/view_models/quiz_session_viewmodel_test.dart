import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/view_models/quiz_session_viewmodel.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';

// Mock repository for testing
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
  Future<List<Quiz>> searchQuizzes(String keyword) async {
    final lower = keyword.toLowerCase();
    return _quizzes.where((q) => q.title.toLowerCase().contains(lower)).toList();
  }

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
}

void main() {
  group('QuizSessionViewModel', () {
    late MockQuizRepository mockRepository;
    late QuizSessionViewModel viewModel;
    late Quiz testQuiz;
    late List<Question> testQuestions;

    setUp(() {
      mockRepository = MockQuizRepository();
      viewModel = QuizSessionViewModel(repository: mockRepository);
      
      testQuiz = Quiz(
        id: 1,
        title: 'Test Quiz',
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

    test('should initialize with default values', () {
      expect(viewModel.quiz, isNull);
      expect(viewModel.questions, isEmpty);
      expect(viewModel.currentQuestionIndex, equals(0));
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.selectedAnswer, isNull);
    });

    test('should load quiz successfully', () async {
      await viewModel.initializeQuiz(1);
      
      expect(viewModel.quiz, equals(testQuiz));
      expect(viewModel.questions, equals(testQuestions));
      expect(viewModel.currentQuestionIndex, equals(0));
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.currentQuestion, equals(testQuestions[0]));
      expect(viewModel.totalQuestions, equals(2));
      expect(viewModel.currentQuestionNumber, equals(1));
    });

    test('should handle quiz not found error', () async {
      await viewModel.initializeQuiz(999);
      
      expect(viewModel.quiz, isNull);
      expect(viewModel.questions, isEmpty);
      expect(viewModel.errorMessage, equals('Quiz not found'));
      expect(viewModel.isLoading, isFalse);
    });

    test('should handle no questions found error', () async {
      final emptyQuiz = Quiz(
        id: 2,
        title: 'Empty Quiz',
        importedAt: DateTime.now(),
        questionCount: 0,
      );
      mockRepository.addQuiz(emptyQuiz);
      
      await viewModel.initializeQuiz(2);
      
      expect(viewModel.quiz, equals(emptyQuiz));
      expect(viewModel.questions, isEmpty);
      expect(viewModel.errorMessage, equals('No questions found for this quiz'));
      expect(viewModel.isLoading, isFalse);
    });

    test('should handle database error', () async {
      mockRepository.setShouldThrowError(true);
      
      await viewModel.initializeQuiz(1);
      
      expect(viewModel.quiz, isNull);
      expect(viewModel.questions, isEmpty);
      expect(viewModel.errorMessage, contains('Failed to load quiz'));
      expect(viewModel.isLoading, isFalse);
    });

    test('should select answer correctly', () async {
      await viewModel.initializeQuiz(1);
      
      viewModel.selectAnswer('B');
      
      expect(viewModel.selectedAnswer, equals('B'));
    });

    test('should navigate to next question', () async {
      await viewModel.initializeQuiz(1);
      
      expect(viewModel.hasNextQuestion, isTrue);
      expect(viewModel.currentQuestionIndex, equals(0));
      
      viewModel.nextQuestion();
      
      expect(viewModel.currentQuestionIndex, equals(1));
      expect(viewModel.currentQuestion, equals(testQuestions[1]));
      expect(viewModel.currentQuestionNumber, equals(2));
      expect(viewModel.selectedAnswer, isNull); // Should reset selection
    });

    test('should navigate to previous question', () async {
      await viewModel.initializeQuiz(1);
      viewModel.nextQuestion(); // Move to second question
      
      expect(viewModel.hasPreviousQuestion, isTrue);
      expect(viewModel.currentQuestionIndex, equals(1));
      
      viewModel.previousQuestion();
      
      expect(viewModel.currentQuestionIndex, equals(0));
      expect(viewModel.currentQuestion, equals(testQuestions[0]));
      expect(viewModel.currentQuestionNumber, equals(1));
      expect(viewModel.selectedAnswer, isNull); // Should reset selection
    });

    test('should not navigate beyond question bounds', () async {
      await viewModel.initializeQuiz(1);
      
      // Try to go to previous question when at first
      viewModel.previousQuestion();
      expect(viewModel.currentQuestionIndex, equals(0));
      
      // Move to last question
      viewModel.nextQuestion();
      expect(viewModel.currentQuestionIndex, equals(1));
      
      // Try to go to next question when at last
      viewModel.nextQuestion();
      expect(viewModel.currentQuestionIndex, equals(1));
    });

    test('should reset quiz session', () async {
      await viewModel.initializeQuiz(1);
      viewModel.selectAnswer('A');
      viewModel.nextQuestion();
      
      viewModel.reset();
      
      expect(viewModel.quiz, isNull);
      expect(viewModel.questions, isEmpty);
      expect(viewModel.currentQuestionIndex, equals(0));
      expect(viewModel.selectedAnswer, isNull);
      expect(viewModel.errorMessage, isNull);
    });

    test('should provide correct navigation state', () async {
      await viewModel.initializeQuiz(1);
      
      // At first question
      expect(viewModel.hasPreviousQuestion, isFalse);
      expect(viewModel.hasNextQuestion, isTrue);
      
      // Move to second question
      viewModel.nextQuestion();
      expect(viewModel.hasPreviousQuestion, isTrue);
      expect(viewModel.hasNextQuestion, isFalse);
    });

    group('Answer Selection and Tracking', () {
      test('should track user answers correctly', () async {
        await viewModel.initializeQuiz(1);
        
        // Select answer for first question
        viewModel.selectAnswer('B');
        expect(viewModel.selectedAnswer, equals('B'));
        expect(viewModel.userAnswers[0], equals('B'));
        expect(viewModel.isCurrentQuestionAnswered, isTrue);
        
        // Move to next question
        viewModel.nextQuestion();
        expect(viewModel.selectedAnswer, isNull); // No answer selected yet
        
        // Select answer for second question
        viewModel.selectAnswer('C');
        expect(viewModel.selectedAnswer, equals('C'));
        expect(viewModel.userAnswers[1], equals('C'));
        expect(viewModel.isCurrentQuestionAnswered, isTrue);
        
        // Check all answers are tracked
        expect(viewModel.userAnswers.length, equals(2));
        expect(viewModel.userAnswers[0], equals('B'));
        expect(viewModel.userAnswers[1], equals('C'));
      });

      test('should preserve answers when navigating between questions', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer first question
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        
        // Answer second question
        viewModel.selectAnswer('C');
        
        // Go back to first question
        viewModel.previousQuestion();
        expect(viewModel.selectedAnswer, equals('B'));
        expect(viewModel.isCurrentQuestionAnswered, isTrue);
        
        // Go forward to second question
        viewModel.nextQuestion();
        expect(viewModel.selectedAnswer, equals('C'));
        expect(viewModel.isCurrentQuestionAnswered, isTrue);
      });

      test('should update answer when reselecting', () async {
        await viewModel.initializeQuiz(1);
        
        // Select first answer
        viewModel.selectAnswer('A');
        expect(viewModel.userAnswers[0], equals('A'));
        
        // Change answer
        viewModel.selectAnswer('B');
        expect(viewModel.selectedAnswer, equals('B'));
        expect(viewModel.userAnswers[0], equals('B'));
      });
    });

    group('Quiz Completion and Scoring', () {
      test('should detect quiz completion correctly', () async {
        await viewModel.initializeQuiz(1);
        
        // Initially not completed
        expect(viewModel.isQuizCompleted, isFalse);
        expect(viewModel.answeredQuestionsCount, equals(0));
        expect(viewModel.isReadyForCompletion, isFalse);
        
        // Answer first question
        viewModel.selectAnswer('B');
        expect(viewModel.isQuizCompleted, isFalse);
        expect(viewModel.answeredQuestionsCount, equals(1));
        
        // Move to second question and answer it
        viewModel.nextQuestion();
        viewModel.selectAnswer('C');
        expect(viewModel.isQuizCompleted, isFalse); // Still not completed until completeQuiz() is called
        expect(viewModel.answeredQuestionsCount, equals(2));
        expect(viewModel.isReadyForCompletion, isTrue);
        
        // Complete the quiz
        viewModel.completeQuiz();
        expect(viewModel.isQuizCompleted, isTrue);
      });

      test('should calculate score correctly', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer first question correctly (B is correct)
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        
        // Answer second question correctly (C is correct)
        viewModel.selectAnswer('C');
        
        // Check score
        expect(viewModel.calculateScore(), equals(2));
        expect(viewModel.getScorePercentage(), equals(100.0));
      });

      test('should calculate partial score correctly', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer first question correctly (B is correct)
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        
        // Answer second question incorrectly (A is wrong, C is correct)
        viewModel.selectAnswer('A');
        
        // Check score
        expect(viewModel.calculateScore(), equals(1));
        expect(viewModel.getScorePercentage(), equals(50.0));
      });

      test('should calculate zero score correctly', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer both questions incorrectly
        viewModel.selectAnswer('A'); // Wrong (correct is B)
        viewModel.nextQuestion();
        viewModel.selectAnswer('A'); // Wrong (correct is C)
        
        // Check score
        expect(viewModel.calculateScore(), equals(0));
        expect(viewModel.getScorePercentage(), equals(0.0));
      });

      test('should handle case-insensitive answer comparison', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer with lowercase
        viewModel.selectAnswer('b'); // Should match 'B'
        viewModel.nextQuestion();
        viewModel.selectAnswer('c'); // Should match 'C'
        
        // Check score
        expect(viewModel.calculateScore(), equals(2));
        expect(viewModel.getScorePercentage(), equals(100.0));
      });

      test('should provide score fraction string', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer first question correctly
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        viewModel.selectAnswer('A'); // Wrong answer
        
        expect(viewModel.getScoreFraction(), equals('1 / 2'));
      });

      test('should provide score percentage string', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer first question correctly
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        viewModel.selectAnswer('A'); // Wrong answer
        
        expect(viewModel.getScorePercentageString(), equals('50.0%'));
      });

      test('should provide appropriate score messages', () async {
        await viewModel.initializeQuiz(1);
        
        // Test 100% score (excellent)
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        viewModel.selectAnswer('C');
        expect(viewModel.getScoreMessage(), equals('Excellent work! 🎉'));
        
        // Reset and test 50% score (keep studying)
        viewModel.retryQuiz();
        viewModel.selectAnswer('A'); // Wrong
        viewModel.nextQuestion();
        viewModel.selectAnswer('A'); // Wrong
        expect(viewModel.getScoreMessage(), equals('Keep studying and try again! 📚'));
      });

      test('should complete quiz and show results', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer all questions
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        viewModel.selectAnswer('C');
        
        // Initially not completed
        expect(viewModel.isQuizCompleted, isFalse);
        
        // Complete the quiz
        viewModel.completeQuiz();
        
        expect(viewModel.isQuizCompleted, isTrue);
      });

      test('should retry quiz correctly', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer all questions and complete
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        viewModel.selectAnswer('C');
        viewModel.completeQuiz();
        
        expect(viewModel.isQuizCompleted, isTrue);
        expect(viewModel.currentQuestionIndex, equals(1));
        expect(viewModel.userAnswers.length, equals(2));
        
        // Retry quiz
        viewModel.retryQuiz();
        
        expect(viewModel.isQuizCompleted, isFalse);
        expect(viewModel.currentQuestionIndex, equals(0));
        expect(viewModel.userAnswers.length, equals(0));
        expect(viewModel.selectedAnswer, isNull);
        expect(viewModel.errorMessage, isNull);
      });

      test('should navigate back to quiz list', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer some questions
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        viewModel.selectAnswer('C');
        viewModel.completeQuiz();
        
        expect(viewModel.isQuizCompleted, isTrue);
        expect(viewModel.quiz, isNotNull);
        
        // Navigate back to quiz list
        viewModel.backToQuizList();
        
        expect(viewModel.quiz, isNull);
        expect(viewModel.questions, isEmpty);
        expect(viewModel.currentQuestionIndex, equals(0));
        expect(viewModel.userAnswers.length, equals(0));
        expect(viewModel.isQuizCompleted, isFalse);
        expect(viewModel.errorMessage, isNull);
      });

      test('should handle empty quiz score calculation', () {
        // Test with no questions loaded
        expect(viewModel.calculateScore(), equals(0));
        expect(viewModel.getScorePercentage(), equals(0.0));
        expect(viewModel.getScoreFraction(), equals('0 / 0'));
        expect(viewModel.getScorePercentageString(), equals('0.0%'));
      });
    });

    group('Edge Cases', () {
      test('should handle single question quiz', () async {
        final singleQuestionQuiz = Quiz(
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
        
        mockRepository.addQuiz(singleQuestionQuiz);
        mockRepository.addQuestions([singleQuestion]);
        
        await viewModel.initializeQuiz(3);
        
        expect(viewModel.hasNextQuestion, isFalse);
        expect(viewModel.hasPreviousQuestion, isFalse);
        expect(viewModel.totalQuestions, equals(1));
        
        // Answer the question
        viewModel.selectAnswer('B');
        expect(viewModel.isReadyForCompletion, isTrue);
        expect(viewModel.calculateScore(), equals(1));
      });

      test('should reset user answers when initializing new quiz', () async {
        await viewModel.initializeQuiz(1);
        
        // Answer some questions
        viewModel.selectAnswer('B');
        viewModel.nextQuestion();
        viewModel.selectAnswer('C');
        
        expect(viewModel.userAnswers.length, equals(2));
        
        // Initialize a different quiz
        final newQuiz = Quiz(
          id: 4,
          title: 'New Quiz',
          importedAt: DateTime.now(),
          questionCount: 1,
        );
        
        const newQuestion = Question(
          id: 4,
          quizId: 4,
          questionText: 'New question?',
          optionA: 'A',
          optionB: 'B',
          optionC: 'C',
          optionD: 'D',
          correctAnswer: 'A',
        );
        
        mockRepository.addQuiz(newQuiz);
        mockRepository.addQuestions([newQuestion]);
        
        await viewModel.initializeQuiz(4);
        
        expect(viewModel.userAnswers.length, equals(0));
        expect(viewModel.selectedAnswer, isNull);
        expect(viewModel.currentQuestionIndex, equals(0));
      });
    });
  });
}

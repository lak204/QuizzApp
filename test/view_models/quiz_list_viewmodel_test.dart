import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/view_models/quiz_list_viewmodel.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';

// Mock QuizRepository for testing
class MockQuizRepository implements QuizRepository {
  List<Quiz> _quizzes = [];
  bool _shouldThrowError = false;
  String _errorMessage = 'Mock error';

  void setQuizzes(List<Quiz> quizzes) {
    _quizzes = quizzes;
  }

  void setShouldThrowError(bool shouldThrow, {String? message}) {
    _shouldThrowError = shouldThrow;
    if (message != null) {
      _errorMessage = message;
    }
  }

  @override
  Future<Quiz> saveQuiz(Quiz quiz, List<dynamic> questions) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    final newQuiz = quiz.copyWith(id: _quizzes.length + 1);
    _quizzes.add(newQuiz);
    return newQuiz;
  }

  @override
  Future<List<Quiz>> getAllQuizzes() async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return List.from(_quizzes);
  }

  @override
  Future<Quiz?> getQuizById(int id) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    try {
      return _quizzes.firstWhere((quiz) => quiz.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Question>> getQuestionsByQuizId(int quizId) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return [];
  }

  @override
  Future<void> deleteQuiz(int quizId) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    _quizzes.removeWhere((quiz) => quiz.id == quizId);
  }

  @override
  Future<void> updateQuiz(Quiz quiz) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    final index = _quizzes.indexWhere((q) => q.id == quiz.id);
    if (index != -1) {
      _quizzes[index] = quiz;
    }
  }

  @override
  Future<void> updateQuizWithQuestions(Quiz quiz, List<Question> questions) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    await updateQuiz(quiz);
    // This mock doesn't persist questions; no further action needed.
  }

  @override
  Future<int> getQuizCount() async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return _quizzes.length;
  }

  @override
  Future<int> getTotalQuestionCount() async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return _quizzes.fold<int>(0, (sum, quiz) => sum + quiz.questionCount);
  }

  @override
  Future<List<Quiz>> getUserQuizzes(String userId) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return _quizzes.where((quiz) => quiz.creatorId == userId).toList();
  }

  @override
  Future<List<Quiz>> getPublicQuizzes() async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return _quizzes.where((quiz) => quiz.isPublic).toList();
  }

  @override
  Future<QuizSession> saveQuizSession(QuizSession session) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return session;
  }

  @override
  Future<List<QuizSession>> getRecentQuizSessions(String userId, {int limit = 10}) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return [];
  }

  @override
  Future<List<Map<String, dynamic>>> getRecentQuizSessionsWithDetails(String userId, {int limit = 10}) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return [];
  }
  
  @override
  Future<void> updateQuizSessionProgress(int sessionId, int currentQuestionIndex, Map<int, String> userAnswers) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
  }
  
  @override
  Future<QuizSession?> getQuizSessionById(int sessionId) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return null;
  }
  
  @override
  Future<QuizSession?> getActiveQuizSession(int quizId, String userId) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return null;
  }
  
  @override
  Future<List<QuizSession>> getActiveSessions(String userId) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
    return [];
  }
  
  @override
  Future<void> deleteQuizSession(int sessionId) async {
    if (_shouldThrowError) throw Exception(_errorMessage);
  }

  @override
  Future<List<Quiz>> searchQuizzes(String keyword) async {
    final lower = keyword.toLowerCase();
    return _quizzes.where((q) => q.title.toLowerCase().contains(lower)).toList();
  }
}

void main() {
  group('QuizListViewModel Tests', () {
    late QuizListViewModel viewModel;
    late MockQuizRepository mockRepository;

    setUp(() {
      mockRepository = MockQuizRepository();
      viewModel = QuizListViewModel(quizRepository: mockRepository);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('should initialize with correct default values', () {
      expect(viewModel.quizzes, isEmpty);
      expect(viewModel.isLoading, false);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.successMessage, isNull);
      expect(viewModel.hasQuizzes, false);
      expect(viewModel.quizCount, 0);
    });

    group('fetchQuizzes', () {
      test('should fetch quizzes successfully', () async {
        // Arrange
        final mockQuizzes = [
          Quiz(
            id: 1,
            title: 'Test Quiz 1',
            importedAt: DateTime.now(),
            questionCount: 5,
          ),
          Quiz(
            id: 2,
            title: 'Test Quiz 2',
            importedAt: DateTime.now(),
            questionCount: 10,
          ),
        ];
        mockRepository.setQuizzes(mockQuizzes);

        // Act
        await viewModel.fetchQuizzes();

        // Assert
        expect(viewModel.quizzes, equals(mockQuizzes));
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.hasQuizzes, true);
        expect(viewModel.quizCount, 2);
      });

      test('should handle empty quiz list', () async {
        // Arrange
        mockRepository.setQuizzes([]);

        // Act
        await viewModel.fetchQuizzes();

        // Assert
        expect(viewModel.quizzes, isEmpty);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.successMessage, 'No quizzes found. Import an Excel file to get started!');
        expect(viewModel.hasQuizzes, false);
        expect(viewModel.quizCount, 0);
      });

      test('should handle repository errors', () async {
        // Arrange
        mockRepository.setShouldThrowError(true, message: 'Database connection failed');

        // Act
        await viewModel.fetchQuizzes();

        // Assert
        expect(viewModel.quizzes, isEmpty);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, 'Failed to load quizzes: Exception: Database connection failed');
        expect(viewModel.successMessage, isNull);
        expect(viewModel.hasQuizzes, false);
        expect(viewModel.quizCount, 0);
      });

      test('should set loading state correctly', () async {
        // Arrange
        mockRepository.setQuizzes([]);

        // Act
        final future = viewModel.fetchQuizzes();
        
        // Assert loading state
        expect(viewModel.isLoading, true);
        
        await future;
        
        // Assert final state
        expect(viewModel.isLoading, false);
      });
    });

    group('refreshQuizzes', () {
      test('should refresh quizzes successfully', () async {
        // Arrange
        final initialQuizzes = [
          Quiz(
            id: 1,
            title: 'Initial Quiz',
            importedAt: DateTime.now(),
            questionCount: 5,
          ),
        ];
        mockRepository.setQuizzes(initialQuizzes);
        await viewModel.fetchQuizzes();

        final updatedQuizzes = [
          Quiz(
            id: 1,
            title: 'Initial Quiz',
            importedAt: DateTime.now(),
            questionCount: 5,
          ),
          Quiz(
            id: 2,
            title: 'New Quiz',
            importedAt: DateTime.now(),
            questionCount: 8,
          ),
        ];
        mockRepository.setQuizzes(updatedQuizzes);

        // Act
        await viewModel.refreshQuizzes();

        // Assert
        expect(viewModel.quizzes, equals(updatedQuizzes));
        expect(viewModel.quizCount, 2);
      });
    });

    group('deleteQuiz', () {
      test('should delete quiz successfully', () async {
        // Arrange
        final mockQuizzes = [
          Quiz(
            id: 1,
            title: 'Quiz to Delete',
            importedAt: DateTime.now(),
            questionCount: 5,
          ),
          Quiz(
            id: 2,
            title: 'Quiz to Keep',
            importedAt: DateTime.now(),
            questionCount: 10,
          ),
        ];
        mockRepository.setQuizzes(mockQuizzes);
        await viewModel.fetchQuizzes();

        // Act
        await viewModel.deleteQuiz(1);

        // Assert
        expect(viewModel.quizzes.length, 1);
        expect(viewModel.quizzes.first.id, 2);
        expect(viewModel.quizzes.first.title, 'Quiz to Keep');
        expect(viewModel.successMessage, 'Quiz deleted successfully');
        expect(viewModel.errorMessage, isNull);
      });

      test('should handle delete errors', () async {
        // Arrange
        final mockQuizzes = [
          Quiz(
            id: 1,
            title: 'Quiz to Delete',
            importedAt: DateTime.now(),
            questionCount: 5,
          ),
        ];
        mockRepository.setQuizzes(mockQuizzes);
        await viewModel.fetchQuizzes();
        mockRepository.setShouldThrowError(true, message: 'Delete failed');

        // Act
        await viewModel.deleteQuiz(1);

        // Assert
        expect(viewModel.quizzes.length, 1); // Quiz should still be in list
        expect(viewModel.errorMessage, 'Failed to delete quiz: Exception: Delete failed');
        expect(viewModel.successMessage, isNull);
      });
    });

    group('getQuizStatistics', () {
      test('should return correct statistics', () async {
        // Arrange
        final mockQuizzes = [
          Quiz(
            id: 1,
            title: 'Quiz 1',
            importedAt: DateTime.now(),
            questionCount: 5,
          ),
          Quiz(
            id: 2,
            title: 'Quiz 2',
            importedAt: DateTime.now(),
            questionCount: 10,
          ),
        ];
        mockRepository.setQuizzes(mockQuizzes);

        // Act
        final stats = await viewModel.getQuizStatistics();

        // Assert
        expect(stats['quizCount'], 2);
        expect(stats['totalQuestions'], 15);
      });

      test('should handle statistics errors gracefully', () async {
        // Arrange
        mockRepository.setShouldThrowError(true, message: 'Statistics error');

        // Act
        final stats = await viewModel.getQuizStatistics();

        // Assert
        expect(stats['quizCount'], 0);
        expect(stats['totalQuestions'], 0);
      });
    });

    group('clearAllData', () {
      test('should clear all data successfully', () async {
        // Arrange
        final mockQuizzes = [
          Quiz(
            id: 1,
            title: 'Quiz 1',
            importedAt: DateTime.now(),
            questionCount: 5,
          ),
        ];
        mockRepository.setQuizzes(mockQuizzes);
        await viewModel.fetchQuizzes();

        // Act
        await viewModel.clearAllData();

        // Assert
        expect(viewModel.quizzes, isEmpty);
        expect(viewModel.successMessage, 'All data cleared');
        expect(viewModel.errorMessage, isNull);
      });
    });

    group('reset', () {
      test('should reset all state', () {
        // Arrange - set some state
        viewModel.reset();

        // Act
        viewModel.reset();

        // Assert
        expect(viewModel.quizzes, isEmpty);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.successMessage, isNull);
        expect(viewModel.hasQuizzes, false);
        expect(viewModel.quizCount, 0);
      });
    });

    group('State Management', () {
      test('should notify listeners when state changes', () {
        bool listenerCalled = false;
        viewModel.addListener(() {
          listenerCalled = true;
        });

        viewModel.reset();
        expect(listenerCalled, true);
      });

      test('should notify listeners when state changes', () {
        bool listenerCalled = false;
        viewModel.addListener(() {
          listenerCalled = true;
        });

        // Reset should trigger listener
        viewModel.reset();
        expect(listenerCalled, true);
      });
    });

    group('Getters', () {
      test('should return correct getter values', () {
        expect(viewModel.quizzes, isA<List<Quiz>>());
        expect(viewModel.isLoading, isA<bool>());
        expect(viewModel.errorMessage, isA<String?>());
        expect(viewModel.successMessage, isA<String?>());
        expect(viewModel.hasQuizzes, isA<bool>());
        expect(viewModel.quizCount, isA<int>());
      });
    });
  });
}

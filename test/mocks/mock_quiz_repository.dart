import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';

/// Shared mock repository for testing
class MockQuizRepository implements QuizRepository {
  final List<Quiz> _quizzes = [];
  final List<Question> _questions = [];

  void addQuiz(Quiz quiz) {
    _quizzes.add(quiz);
  }

  void addQuestions(List<Question> questions) {
    _questions.addAll(questions);
  }

  @override
  Future<Quiz> saveQuiz(Quiz quiz, List<Question> questions) async {
    _quizzes.add(quiz);
    _questions.addAll(questions);
    return quiz;
  }

  @override
  Future<List<Quiz>> getAllQuizzes() async {
    return List.from(_quizzes);
  }

  @override
  Future<Quiz?> getQuizById(int id) async {
    try {
      return _quizzes.firstWhere((quiz) => quiz.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Question>> getQuestionsByQuizId(int quizId) async {
    return _questions.where((question) => question.quizId == quizId).toList();
  }

  @override
  Future<void> deleteQuiz(int quizId) async {
    _quizzes.removeWhere((quiz) => quiz.id == quizId);
    _questions.removeWhere((question) => question.quizId == quizId);
  }

  @override
  Future<void> updateQuiz(Quiz quiz) async {
    final index = _quizzes.indexWhere((q) => q.id == quiz.id);
    if (index != -1) {
      _quizzes[index] = quiz;
    }
  }

  @override
  Future<void> updateQuizWithQuestions(Quiz quiz, List<Question> questions) async {
    // Update quiz
    await updateQuiz(quiz);
    // Replace questions for this quiz
    _questions.removeWhere((q) => q.quizId == quiz.id);
    _questions.addAll(questions);
  }

  @override
  Future<int> getQuizCount() async {
    return _quizzes.length;
  }

  @override
  Future<int> getTotalQuestionCount() async {
    return _questions.length;
  }

  @override
  Future<List<Quiz>> getUserQuizzes(String userId) async => 
      _quizzes.where((quiz) => quiz.creatorId == userId).toList();

  @override
  Future<List<Quiz>> getPublicQuizzes() async => 
      _quizzes.where((quiz) => quiz.isPublic).toList();

  @override
  Future<QuizSession> saveQuizSession(QuizSession session) async => session;

  @override
  Future<List<QuizSession>> getRecentQuizSessions(String userId, {int limit = 10}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getRecentQuizSessionsWithDetails(String userId, {int limit = 10}) async => [];
  
  // New methods for progress tracking
  @override
  Future<void> updateQuizSessionProgress(
    int sessionId,
    int currentQuestionIndex,
    Map<int, String> userAnswers,
  ) async {}
  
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


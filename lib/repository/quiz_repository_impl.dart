import 'package:simple_quiz_app/repository/quiz_repository.dart';
import 'package:simple_quiz_app/data/local/quiz_local_datasource.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';

/// Concrete implementation of QuizRepository using local data source
class QuizRepositoryImpl implements QuizRepository {
  final QuizLocalDataSource _localDataSource;

  QuizRepositoryImpl({QuizLocalDataSource? localDataSource})
      : _localDataSource = localDataSource ?? QuizLocalDataSource();

  @override
  Future<Quiz> saveQuiz(Quiz quiz, List<Question> questions) async {
    return await _localDataSource.saveQuiz(quiz, questions);
  }

  @override
  Future<List<Quiz>> getAllQuizzes() async {
    return await _localDataSource.getAllQuizzes();
  }

  @override
  Future<List<Quiz>> getUserQuizzes(String userId) async {
    return await _localDataSource.getUserQuizzes(userId);
  }

  @override
  Future<List<Quiz>> getPublicQuizzes() async {
    return await _localDataSource.getPublicQuizzes();
  }

  @override
  Future<Quiz?> getQuizById(int id) async {
    return await _localDataSource.getQuizById(id);
  }

  @override
  Future<List<Question>> getQuestionsByQuizId(int quizId) async {
    return await _localDataSource.getQuestionsByQuizId(quizId);
  }

  @override
  Future<void> deleteQuiz(int quizId) async {
    await _localDataSource.deleteQuiz(quizId);
  }

  @override
  Future<void> updateQuiz(Quiz quiz) async {
    await _localDataSource.updateQuiz(quiz);
  }

  @override
  Future<void> updateQuizWithQuestions(Quiz quiz, List<Question> questions) async {
    await _localDataSource.updateQuizWithQuestions(quiz, questions);
  }

  @override
  Future<int> getQuizCount() async {
    return await _localDataSource.getQuizCount();
  }

  @override
  Future<int> getTotalQuestionCount() async {
    return await _localDataSource.getTotalQuestionCount();
  }

  @override
  Future<QuizSession> saveQuizSession(QuizSession session) async {
    return await _localDataSource.saveQuizSession(session);
  }

  @override
  Future<List<QuizSession>> getRecentQuizSessions(String userId, {int limit = 10}) async {
    return await _localDataSource.getRecentQuizSessions(userId, limit: limit);
  }

  @override
  Future<List<Map<String, dynamic>>> getRecentQuizSessionsWithDetails(String userId, {int limit = 10}) async {
    return await _localDataSource.getRecentQuizSessionsWithDetails(userId, limit: limit);
  }
  
  // NEW METHODS FOR PROGRESS TRACKING
  
  @override
  Future<void> updateQuizSessionProgress(
    int sessionId,
    int currentQuestionIndex,
    Map<int, String> userAnswers,
  ) async {
    return await _localDataSource.updateQuizSessionProgress(
      sessionId,
      currentQuestionIndex,
      userAnswers,
    );
  }
  
  @override
  Future<QuizSession?> getQuizSessionById(int sessionId) async {
    return await _localDataSource.getQuizSessionById(sessionId);
  }
  
  @override
  Future<QuizSession?> getActiveQuizSession(int quizId, String userId) async {
    return await _localDataSource.getActiveQuizSession(quizId, userId);
  }
  
  @override
  Future<List<QuizSession>> getActiveSessions(String userId) async {
    return await _localDataSource.getActiveSessions(userId);
  }
  
  @override
  Future<void> deleteQuizSession(int sessionId) async {
    return await _localDataSource.deleteQuizSession(sessionId);
  }

  @override
  Future<List<Quiz>> searchQuizzes(String keyword) async {
    final all = await _localDataSource.getAllQuizzes();
    final lower = keyword.toLowerCase();
    return all.where((q) {
      final inTitle = q.title.toLowerCase().contains(lower);
      final inDesc = (q.description ?? '').toLowerCase().contains(lower);
      final inCategory = (q.category ?? '').toLowerCase().contains(lower);
      final inDifficulty = (q.difficulty ?? '').toLowerCase().contains(lower);
      final inTags = (q.tags).map((t) => t.toLowerCase()).any((t) => t.contains(lower));
      return inTitle || inDesc || inCategory || inDifficulty || inTags;
    }).toList();
  }
}

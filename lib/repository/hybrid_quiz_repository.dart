import 'package:simple_quiz_app/core/config/app_config.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';
import 'package:simple_quiz_app/repository/quiz_repository_impl.dart';
import 'package:simple_quiz_app/repository/quiz_repository_supabase.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';

/// Repository that routes calls to Supabase when online and enabled,
/// otherwise falls back to local SQLite implementation.
class HybridQuizRepository implements QuizRepository {
  final QuizRepositoryImpl _local;
  final QuizRepositorySupabase _remote;

  HybridQuizRepository()
      : _local = QuizRepositoryImpl(),
        _remote = QuizRepositorySupabase();

  Future<bool> _isOnlineAndEnabled() async {
    // To avoid platform/package issues (e.g., connectivity_plus on Windows),
    // we conservatively return false here, which uses the local repository.
    // If Supabase online search is desired, wire this to a platform-appropriate
    // connectivity check and ensure the dependency is available.
    if (!AppConfig.enableSupabase) return false;
    return false;
  }

  // Reads
  @override
  Future<List<Quiz>> getPublicQuizzes() async {
    if (await _isOnlineAndEnabled()) {
      try {
        final remote = await _remote.getPublicQuizzes();
        // If remote has items, use it; otherwise fall back to local
        if (remote.isNotEmpty) return remote;
      } catch (_) {
        // Ignore and fall through to local
      }
    }
    return _local.getPublicQuizzes();
  }

  @override
  Future<List<Quiz>> getAllQuizzes() => _local.getAllQuizzes();

  @override
  Future<List<Quiz>> getUserQuizzes(String userId) async {
    if (await _isOnlineAndEnabled()) {
      // Not implemented remote side yet -> use local for now
      return _local.getUserQuizzes(userId);
    }
    return _local.getUserQuizzes(userId);
  }

  @override
  Future<Quiz?> getQuizById(int id) => _local.getQuizById(id);

  @override
  Future<List<Question>> getQuestionsByQuizId(int quizId) => _local.getQuestionsByQuizId(quizId);

  @override
  Future<List<Quiz>> searchQuizzes(String keyword) async {
    if (await _isOnlineAndEnabled()) {
      try {
        final remote = await _remote.searchQuizzes(keyword);
        if (remote.isNotEmpty) return remote;
      } catch (_) {}
    }
    return _local.searchQuizzes(keyword);
  }

  // Mutations: keep local behavior for now
  @override
  Future<Quiz> saveQuiz(Quiz quiz, List<Question> questions) => _local.saveQuiz(quiz, questions);

  @override
  Future<void> deleteQuiz(int quizId) => _local.deleteQuiz(quizId);

  @override
  Future<void> updateQuiz(Quiz quiz) => _local.updateQuiz(quiz);

  @override
  Future<void> updateQuizWithQuestions(Quiz quiz, List<Question> questions) => _local.updateQuizWithQuestions(quiz, questions);

  @override
  Future<int> getQuizCount() => _local.getQuizCount();

  @override
  Future<int> getTotalQuestionCount() => _local.getTotalQuestionCount();

  // Sessions - keep local for now
  @override
  Future<QuizSession> saveQuizSession(QuizSession session) => _local.saveQuizSession(session);

  @override
  Future<List<QuizSession>> getRecentQuizSessions(String userId, {int limit = 10}) => _local.getRecentQuizSessions(userId, limit: limit);

  @override
  Future<List<Map<String, dynamic>>> getRecentQuizSessionsWithDetails(String userId, {int limit = 10}) => _local.getRecentQuizSessionsWithDetails(userId, limit: limit);

  @override
  Future<void> updateQuizSessionProgress(int sessionId, int currentQuestionIndex, Map<int, String> userAnswers) => _local.updateQuizSessionProgress(sessionId, currentQuestionIndex, userAnswers);

  @override
  Future<QuizSession?> getQuizSessionById(int sessionId) => _local.getQuizSessionById(sessionId);

  @override
  Future<QuizSession?> getActiveQuizSession(int quizId, String userId) => _local.getActiveQuizSession(quizId, userId);

  @override
  Future<List<QuizSession>> getActiveSessions(String userId) => _local.getActiveSessions(userId);

  @override
  Future<void> deleteQuizSession(int sessionId) => _local.deleteQuizSession(sessionId);
}



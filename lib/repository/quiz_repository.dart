import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';

/// Abstract repository interface for quiz data operations
abstract class QuizRepository {
  /// Save a quiz and its questions
  Future<Quiz> saveQuiz(Quiz quiz, List<Question> questions);
  
  /// Get all quizzes
  Future<List<Quiz>> getAllQuizzes();
  
  /// Get quizzes created by a specific user
  Future<List<Quiz>> getUserQuizzes(String userId);
  
  /// Get all public quizzes
  Future<List<Quiz>> getPublicQuizzes();
  
  /// Get a quiz by ID
  Future<Quiz?> getQuizById(int id);
  
  /// Get all questions for a specific quiz
  Future<List<Question>> getQuestionsByQuizId(int quizId);
  
  /// Delete a quiz and all its questions
  Future<void> deleteQuiz(int quizId);
  
  /// Update a quiz
  Future<void> updateQuiz(Quiz quiz);

  /// Update a quiz and replace all its questions
  Future<void> updateQuizWithQuestions(Quiz quiz, List<Question> questions);
  
  /// Get the total number of quizzes
  Future<int> getQuizCount();
  
  /// Get the total number of questions across all quizzes
  Future<int> getTotalQuestionCount();
  
  /// Save a quiz session
  Future<QuizSession> saveQuizSession(QuizSession session);
  
  /// Get recent quiz sessions for a user
  Future<List<QuizSession>> getRecentQuizSessions(String userId, {int limit = 10});
  
  /// Get quiz sessions with quiz details
  Future<List<Map<String, dynamic>>> getRecentQuizSessionsWithDetails(String userId, {int limit = 10});
  
  // NEW METHODS FOR PROGRESS TRACKING
  
  /// Update quiz session progress (for auto-save)
  Future<void> updateQuizSessionProgress(
    int sessionId,
    int currentQuestionIndex,
    Map<int, String> userAnswers,
  );
  
  /// Get a quiz session by ID
  Future<QuizSession?> getQuizSessionById(int sessionId);
  
  /// Get active (incomplete) session for a quiz and user
  Future<QuizSession?> getActiveQuizSession(int quizId, String userId);
  
  /// Get all active sessions for a user
  Future<List<QuizSession>> getActiveSessions(String userId);
  
  /// Delete a quiz session
  Future<void> deleteQuizSession(int sessionId);

  Future<List<Quiz>> searchQuizzes(String keyword);
}

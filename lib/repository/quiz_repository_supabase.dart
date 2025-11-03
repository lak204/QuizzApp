import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:simple_quiz_app/data/services/supabase_service.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';

/// Minimal Supabase implementation: focuses on read operations used on Home Screen.
/// Other methods throw [UnsupportedError] for now and should be implemented as needed.
class QuizRepositorySupabase implements QuizRepository {
  final SupabaseClient _client;

  QuizRepositorySupabase() : _client = SupabaseService.instance.client;

  @override
  Future<List<Quiz>> getPublicQuizzes() async {
    // Use view quiz_details to fetch public quizzes
    final data = await _client
        .from('quiz_details')
        .select()
        .eq('is_public', true)
        .order('created_at', ascending: false)
        .limit(50);

    return (data as List<dynamic>).map((row) {
      final map = row as Map<String, dynamic>;
      return Quiz(
        id: null, // Supabase UUID not mapped to local int id
        title: map['title'] as String,
        description: map['description'] as String?,
        category: map['category_name'] as String?,
        difficulty: map['difficulty'] as String?,
        importedAt: DateTime.parse((map['created_at'] as String)),
        questionCount: (map['question_count'] as int?) ?? 0,
        creatorId: null,
        isPublic: (map['is_public'] as bool?) ?? true,
        tags: (map['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
    }).toList();
  }

  // ========= Additional getters for Supabase UUID-based flow =========
  Future<Quiz?> getQuizByUuid(String quizUuid) async {
    final data = await _client
        .from('quizzes')
        .select('title, description, difficulty, is_public, tags, question_count, created_at')
        .eq('id', quizUuid)
        .maybeSingle();
    if (data == null) return null;
    final map = Map<String, dynamic>.from(data);
    return Quiz(
      id: null,
      title: map['title'] as String,
      description: map['description'] as String?,
      category: null,
      difficulty: map['difficulty'] as String?,
      importedAt: DateTime.parse(map['created_at'] as String),
      questionCount: (map['question_count'] as int?) ?? 0,
      creatorId: null,
      isPublic: (map['is_public'] as bool?) ?? false,
      tags: (map['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  Future<List<Question>> getQuestionsByQuizUuid(String quizUuid) async {
    final data = await _client
        .from('questions')
        .select('question_text, option_a, option_b, option_c, option_d, correct_answer, explanation')
        .eq('quiz_id', quizUuid)
        .order('"order"', ascending: true);

    final rows = (data as List<dynamic>? ) ?? const [];
    return rows.map((row) {
      final m = row as Map<String, dynamic>;
      return Question(
        id: null,
        quizId: null,
        questionText: m['question_text'] as String,
        optionA: m['option_a'] as String,
        optionB: m['option_b'] as String,
        optionC: m['option_c'] as String,
        optionD: m['option_d'] as String,
        correctAnswer: m['correct_answer'] as String,
        explanation: m['explanation'] as String?,
      );
    }).toList();
  }

  // Below methods are not yet implemented in Supabase layer
  @override
  Future<Quiz> saveQuiz(Quiz quiz, List<Question> questions) {
    throw UnsupportedError('saveQuiz not implemented for Supabase yet');
  }

  @override
  Future<List<Quiz>> getAllQuizzes() {
    throw UnsupportedError('getAllQuizzes not implemented for Supabase yet');
  }

  @override
  Future<List<Quiz>> getUserQuizzes(String userId) async {
    // Use RPC get_my_quizzes(p_user_id)
    final data = await _client.rpc('get_my_quizzes', params: {
      'p_user_id': userId,
      'p_limit': 50,
      'p_offset': 0,
    });

    final rows = (data as List<dynamic>?) ?? const [];
    return rows.map((row) {
      final map = row as Map<String, dynamic>;
      return Quiz(
        id: null, // local int id not used for Supabase
        title: map['title'] as String,
        description: map['description'] as String?
            ,
        category: map['category_name'] as String?,
        difficulty: map['difficulty'] as String?,
        importedAt: DateTime.parse(map['created_at'] as String),
        questionCount: (map['question_count'] as int?) ?? 0,
        creatorId: null,
        isPublic: (map['is_public'] as bool?) ?? false,
        tags: (map['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
    }).toList();
  }

  @override
  Future<Quiz?> getQuizById(int id) {
    throw UnsupportedError('getQuizById not implemented for Supabase');
  }

  @override
  Future<List<Question>> getQuestionsByQuizId(int quizId) {
    throw UnsupportedError('getQuestionsByQuizId not implemented for Supabase');
  }

  @override
  Future<void> deleteQuiz(int quizId) {
    throw UnsupportedError('deleteQuiz not implemented for Supabase');
  }

  @override
  Future<void> updateQuiz(Quiz quiz) {
    throw UnsupportedError('updateQuiz not implemented for Supabase');
  }

  @override
  Future<void> updateQuizWithQuestions(Quiz quiz, List<Question> questions) {
    throw UnsupportedError('updateQuizWithQuestions not implemented for Supabase');
  }

  @override
  Future<int> getQuizCount() {
    throw UnsupportedError('getQuizCount not implemented for Supabase');
  }

  @override
  Future<int> getTotalQuestionCount() {
    throw UnsupportedError('getTotalQuestionCount not implemented for Supabase');
  }

  @override
  Future<QuizSession> saveQuizSession(QuizSession session) {
    throw UnsupportedError('saveQuizSession not implemented for Supabase');
  }

  @override
  Future<List<QuizSession>> getRecentQuizSessions(String userId, {int limit = 10}) {
    throw UnsupportedError('getRecentQuizSessions not implemented for Supabase');
  }

  @override
  Future<List<Map<String, dynamic>>> getRecentQuizSessionsWithDetails(String userId, {int limit = 10}) async {
    // Use RPC get_recent_activity(p_user_id, p_limit)
    final data = await _client.rpc('get_recent_activity', params: {
      'p_user_id': userId,
      'p_limit': limit,
    });

    final rows = (data as List<dynamic>?) ?? const [];
    // Map snake_case from SQL to camelCase expected by UI
    return rows.map((row) {
      final m = row as Map<String, dynamic>;
      return {
        'sessionId': m['session_id'] as String?,
        'quizId': m['quiz_id'] as String?,
        'quizTitle': m['quiz_title'] as String?,
        'quizDifficulty': m['quiz_difficulty'] as String?,
        'categoryName': m['category_name'] as String?,
        'categoryColor': m['category_color'] as String?,
        'currentQuestionIndex': m['current_question_index'] as int? ?? 0,
        'totalQuestions': m['total_questions'] as int? ?? 0,
        // progress_percentage comes as decimal -> convert to int percentage
        'progressPercentage': ((m['progress_percentage'] as num?)?.round()) ?? 0,
        'score': m['score'] as int?,
        'isCompleted': (m['is_completed'] as bool?) ?? false,
        'startedAt': (m['started_at'] as String?),
        'completedAt': (m['completed_at'] as String?),
        'lastUpdatedAt': (m['last_updated_at'] as String?),
        // answeredCount is not provided by SQL function; derive from percentage if needed in UI
        // UI currently guards when null; we omit to keep contract minimal.
      };
    }).toList();
  }

  @override
  Future<void> updateQuizSessionProgress(int sessionId, int currentQuestionIndex, Map<int, String> userAnswers) {
    throw UnsupportedError('updateQuizSessionProgress not implemented for Supabase');
  }

  @override
  Future<QuizSession?> getQuizSessionById(int sessionId) {
    throw UnsupportedError('getQuizSessionById not implemented for Supabase');
  }

  @override
  Future<QuizSession?> getActiveQuizSession(int quizId, String userId) {
    throw UnsupportedError('getActiveQuizSession not implemented for Supabase');
  }

  @override
  Future<List<QuizSession>> getActiveSessions(String userId) {
    throw UnsupportedError('getActiveSessions not implemented for Supabase');
  }

  @override
  Future<void> deleteQuizSession(int sessionId) {
    throw UnsupportedError('deleteQuizSession not implemented for Supabase');
  }

  // =====================================================
  // Supabase-specific session helpers (UUID-based)
  // These are not part of the interface but will be used by screens
  // during the Supabase migration of the session flow.
  // =====================================================

  Future<String> createOrResumeSession({
    required String quizId, // UUID
    required String userId, // UUID
    required int totalQuestions,
  }) async {
    // Try to find existing active session
    final existing = await _client
        .from('quiz_sessions')
        .select('id')
        .eq('user_id', userId)
        .eq('quiz_id', quizId)
        .eq('is_completed', false)
        .order('last_updated_at', ascending: false)
        .limit(1);

    if (existing.isNotEmpty) {
      final firstItem = existing.first;
      return firstItem['id'] as String;
    }

    // Create new session
    final insert = await _client
        .from('quiz_sessions')
        .insert({
          'user_id': userId,
          'quiz_id': quizId,
          'total_questions': totalQuestions,
          'current_question_index': 0,
          'user_answers': {},
          'is_completed': false,
        })
        .select('id')
        .single();

    final id = insert['id'];
    return id is String ? id : id.toString();
  }

  Future<Map<String, dynamic>?> fetchSession(String sessionId) async {
    final data = await _client
        .from('quiz_sessions')
        .select()
        .eq('id', sessionId)
        .maybeSingle();
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  Future<void> updateSessionProgress({
    required String sessionId,
    required int currentQuestionIndex,
    required Map<int, String> userAnswers,
    int? score,
    bool complete = false,
  }) async {
    final answersJson = userAnswers.map((k, v) => MapEntry(k.toString(), v));
    final updatePayload = <String, dynamic>{
      'current_question_index': currentQuestionIndex,
      'user_answers': answersJson,
    };
    if (score != null) updatePayload['score'] = score;
    if (complete) {
      updatePayload['is_completed'] = true;
      updatePayload['completed_at'] = DateTime.now().toIso8601String();
    }

    await _client
        .from('quiz_sessions')
        .update(updatePayload)
        .eq('id', sessionId);
  }

  Future<void> deleteSession(String sessionId) async {
    await _client.from('quiz_sessions').delete().eq('id', sessionId);
  }

  @override
  Future<List<Quiz>> searchQuizzes(String keyword) async {
    final data = await _client
        .from('quiz_details')
        .select()
        .ilike('title', '%$keyword%')
        .order('created_at', ascending: false)
        .limit(50);

    return (data as List<dynamic>).map((row) {
      final map = row as Map<String, dynamic>;
      return Quiz(
        id: null,
        title: map['title'] as String,
        description: map['description'] as String?,
        category: map['category_name'] as String?,
        difficulty: map['difficulty'] as String?,
        importedAt: DateTime.parse((map['created_at'] as String)),
        questionCount: (map['question_count'] as int?) ?? 0,
        creatorId: null,
        isPublic: (map['is_public'] as bool?) ?? true,
        tags: (map['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
    }).toList();
  }
}



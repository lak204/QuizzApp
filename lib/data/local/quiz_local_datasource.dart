import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:simple_quiz_app/data/local/database_helper.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';

/// Local data source for quiz and question database operations
class QuizLocalDataSource {
  final DatabaseHelper _databaseHelper;

  QuizLocalDataSource({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper();

  /// Save a quiz and its questions to the database
  /// Returns the saved quiz with the generated ID
  Future<Quiz> saveQuiz(Quiz quiz, List<Question> questions) async {
    final db = await _databaseHelper.database;
    
    try {
      await db.transaction((txn) async {
        // Insert quiz
        final quizId = await txn.insert(
          'quizzes',
          quiz.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        // Insert questions with the quiz ID
        for (final question in questions) {
          final questionMap = question.toMap();
          questionMap['quizId'] = quizId;
          
          await txn.insert(
            'questions',
            questionMap,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });

      // Return the saved quiz with the generated ID
      return quiz.copyWith(id: await _getLastInsertedQuizId());
    } catch (e) {
      throw DatabaseException('Failed to save quiz: ${e.toString()}');
    }
  }

  /// Get all quizzes from the database
  Future<List<Quiz>> getAllQuizzes() async {
    final db = await _databaseHelper.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT q.*, COUNT(qu.id) as questionCount
        FROM quizzes q
        LEFT JOIN questions qu ON q.id = qu.quizId
        GROUP BY q.id
        ORDER BY q.importedAt DESC
      ''');

      return maps.map((map) => Quiz.fromMap(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get quizzes: ${e.toString()}');
    }
  }

  /// Get a quiz by ID
  Future<Quiz?> getQuizById(int id) async {
    final db = await _databaseHelper.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT q.*, COUNT(qu.id) as questionCount
        FROM quizzes q
        LEFT JOIN questions qu ON q.id = qu.quizId
        WHERE q.id = ?
        GROUP BY q.id
      ''', [id]);

      if (maps.isEmpty) {
        return null;
      }

      return Quiz.fromMap(maps.first);
    } catch (e) {
      throw DatabaseException('Failed to get quiz by ID: ${e.toString()}');
    }
  }

  /// Get all questions for a specific quiz
  Future<List<Question>> getQuestionsByQuizId(int quizId) async {
    final db = await _databaseHelper.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'questions',
        where: 'quizId = ?',
        whereArgs: [quizId],
        orderBy: 'id ASC',
      );

      return maps.map((map) => Question.fromMap(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get questions: ${e.toString()}');
    }
  }

  /// Delete a quiz and all its questions
  Future<void> deleteQuiz(int quizId) async {
    final db = await _databaseHelper.database;
    
    try {
      await db.transaction((txn) async {
        // Delete questions first (due to foreign key constraint)
        await txn.delete(
          'questions',
          where: 'quizId = ?',
          whereArgs: [quizId],
        );

        // Delete quiz
        await txn.delete(
          'quizzes',
          where: 'id = ?',
          whereArgs: [quizId],
        );
      });
    } catch (e) {
      throw DatabaseException('Failed to delete quiz: ${e.toString()}');
    }
  }

  /// Update a quiz
  Future<void> updateQuiz(Quiz quiz) async {
    final db = await _databaseHelper.database;
    
    try {
      await db.update(
        'quizzes',
        quiz.toMap(),
        where: 'id = ?',
        whereArgs: [quiz.id],
      );
    } catch (e) {
      throw DatabaseException('Failed to update quiz: ${e.toString()}');
    }
  }

  /// Update a quiz and replace all its questions in a single transaction
  Future<void> updateQuizWithQuestions(Quiz quiz, List<Question> questions) async {
    final db = await _databaseHelper.database;
    try {
      await db.transaction((txn) async {
        // Update quiz row
        await txn.update(
          'quizzes',
          quiz.toMap(),
          where: 'id = ?',
          whereArgs: [quiz.id],
        );

        // Remove existing questions
        await txn.delete(
          'questions',
          where: 'quizId = ?',
          whereArgs: [quiz.id],
        );

        // Insert replacement questions
        for (final question in questions) {
          final questionMap = question.toMap();
          questionMap['quizId'] = quiz.id;

          await txn.insert(
            'questions',
            questionMap,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });
    } catch (e) {
      throw DatabaseException('Failed to update quiz with questions: ${e.toString()}');
    }
  }

  /// Get the total number of quizzes
  Future<int> getQuizCount() async {
    final db = await _databaseHelper.database;
    
    try {
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM quizzes');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      throw DatabaseException('Failed to get quiz count: ${e.toString()}');
    }
  }

  /// Get the total number of questions across all quizzes
  Future<int> getTotalQuestionCount() async {
    final db = await _databaseHelper.database;
    
    try {
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM questions');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      throw DatabaseException('Failed to get total question count: ${e.toString()}');
    }
  }

  /// Get the last inserted quiz ID
  Future<int> _getLastInsertedQuizId() async {
    final db = await _databaseHelper.database;
    
    try {
      final result = await db.rawQuery('SELECT last_insert_rowid() as id');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      throw DatabaseException('Failed to get last inserted quiz ID: ${e.toString()}');
    }
  }

  /// Clear all data (for testing purposes)
  Future<void> clearAllData() async {
    final db = await _databaseHelper.database;
    
    try {
      await db.transaction((txn) async {
        await txn.delete('questions');
        await txn.delete('quizzes');
      });
    } catch (e) {
      throw DatabaseException('Failed to clear all data: ${e.toString()}');
    }
  }

  /// Get quizzes created by a specific user
  Future<List<Quiz>> getUserQuizzes(String userId) async {
    final db = await _databaseHelper.database;
    
    try {
      // Get ALL quizzes created by the user (both public and private)
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT q.*, COUNT(qu.id) as questionCount
        FROM quizzes q
        LEFT JOIN questions qu ON q.id = qu.quizId
        WHERE q.creatorId = ?
        GROUP BY q.id
        ORDER BY q.importedAt DESC
      ''', [userId]);

      return maps.map((map) => Quiz.fromMap(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get user quizzes: ${e.toString()}');
    }
  }

  /// Get all public quizzes (available to all users)
  Future<List<Quiz>> getPublicQuizzes() async {
    final db = await _databaseHelper.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT q.*, COUNT(qu.id) as questionCount
        FROM quizzes q
        LEFT JOIN questions qu ON q.id = qu.quizId
        WHERE q.isPublic = 1
        GROUP BY q.id
        ORDER BY q.importedAt DESC
      ''');

      return maps.map((map) => Quiz.fromMap(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get public quizzes: ${e.toString()}');
    }
  }

  /// Save a quiz session
  Future<QuizSession> saveQuizSession(QuizSession session) async {
    final db = await _databaseHelper.database;
    
    try {
      final sessionId = await db.insert(
        'quiz_sessions',
        session.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      return session.copyWith(id: sessionId);
    } catch (e) {
      throw DatabaseException('Failed to save quiz session: ${e.toString()}');
    }
  }

  /// Get recent quiz sessions for a user
  Future<List<QuizSession>> getRecentQuizSessions(String userId, {int limit = 10}) async {
    final db = await _databaseHelper.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'quiz_sessions',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'startedAt DESC',
        limit: limit,
      );

      return maps.map((map) => QuizSession.fromMap(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get recent quiz sessions: ${e.toString()}');
    }
  }

  /// Get quiz sessions with quiz details (for displaying recent activity)
  Future<List<Map<String, dynamic>>> getRecentQuizSessionsWithDetails(String userId, {int limit = 10}) async {
    final db = await _databaseHelper.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT 
          qs.*,
          q.title as quizTitle,
          q.category as quizCategory,
          q.difficulty as quizDifficulty
        FROM quiz_sessions qs
        INNER JOIN quizzes q ON qs.quizId = q.id
        WHERE qs.userId = ?
        ORDER BY qs.lastUpdatedAt DESC
        LIMIT ?
      ''', [userId, limit]);

      // Process maps to add calculated fields
      return maps.map((map) {
        // Parse userAnswers to count answered questions
        int answeredCount = 0;
        final userAnswersStr = map['userAnswers'] as String?;
        if (userAnswersStr != null && userAnswersStr.isNotEmpty && userAnswersStr != '{}') {
          try {
            final decoded = jsonDecode(userAnswersStr);
            if (decoded is Map) {
              answeredCount = decoded.length;
            }
          } catch (e) {
            // If parsing fails, answeredCount remains 0
          }
        }

        // Calculate progress percentage
        final totalQuestions = map['totalQuestions'] as int? ?? 0;
        final progressPercentage = totalQuestions > 0 
            ? ((answeredCount / totalQuestions) * 100).round()
            : 0;

        // Determine if completed
        final completedAt = map['completedAt'];
        final isCompleted = completedAt != null && completedAt.toString().isNotEmpty;

        // Add calculated fields
        return {
          ...map,
          'answeredQuestionsCount': answeredCount,
          'progressPercentage': progressPercentage,
          'isCompleted': isCompleted,
        };
      }).toList();
    } catch (e) {
      throw DatabaseException('Failed to get recent quiz sessions with details: ${e.toString()}');
    }
  }
  
  // =====================================================
  // NEW METHODS FOR PROGRESS TRACKING
  // =====================================================
  
  /// Update quiz session progress (for auto-save)
  Future<void> updateQuizSessionProgress(
    int sessionId,
    int currentQuestionIndex,
    Map<int, String> userAnswers,
  ) async {
    final db = await _databaseHelper.database;
    
    try {
      // Convert userAnswers to JSON string
      final answersJson = jsonEncode(
        userAnswers.map((key, value) => MapEntry(key.toString(), value)),
      );
      
      await db.update(
        'quiz_sessions',
        {
          'currentQuestionIndex': currentQuestionIndex,
          'userAnswers': answersJson,
          'lastUpdatedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [sessionId],
      );
    } catch (e) {
      throw DatabaseException('Failed to update quiz session progress: ${e.toString()}');
    }
  }
  
  /// Get a quiz session by ID
  Future<QuizSession?> getQuizSessionById(int sessionId) async {
    final db = await _databaseHelper.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'quiz_sessions',
        where: 'id = ?',
        whereArgs: [sessionId],
        limit: 1,
      );

      if (maps.isEmpty) return null;
      return QuizSession.fromMap(maps.first);
    } catch (e) {
      throw DatabaseException('Failed to get quiz session: ${e.toString()}');
    }
  }
  
  /// Get active (incomplete) session for a quiz and user
  Future<QuizSession?> getActiveQuizSession(int quizId, String userId) async {
    final db = await _databaseHelper.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'quiz_sessions',
        where: 'userId = ? AND quizId = ? AND completedAt IS NULL',
        whereArgs: [userId, quizId],
        orderBy: 'startedAt DESC',
        limit: 1,
      );

      if (maps.isEmpty) return null;
      return QuizSession.fromMap(maps.first);
    } catch (e) {
      throw DatabaseException('Failed to get active quiz session: ${e.toString()}');
    }
  }
  
  /// Get all active sessions for a user
  Future<List<QuizSession>> getActiveSessions(String userId) async {
    final db = await _databaseHelper.database;
    
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'quiz_sessions',
        where: 'userId = ? AND completedAt IS NULL',
        whereArgs: [userId],
        orderBy: 'lastUpdatedAt DESC',
      );

      return maps.map((map) => QuizSession.fromMap(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get active sessions: ${e.toString()}');
    }
  }
  
  /// Delete a quiz session
  Future<void> deleteQuizSession(int sessionId) async {
    final db = await _databaseHelper.database;
    
    try {
      await db.delete(
        'quiz_sessions',
        where: 'id = ?',
        whereArgs: [sessionId],
      );
    } catch (e) {
      throw DatabaseException('Failed to delete quiz session: ${e.toString()}');
    }
  }
}

/// Custom exception for database operations
class DatabaseException implements Exception {
  final String message;
  
  const DatabaseException(this.message);
  
  @override
  String toString() => 'DatabaseException: $message';
}

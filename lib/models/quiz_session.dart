import 'dart:convert';

/// QuizSession model for tracking quiz activity with progress tracking
class QuizSession {
  final int? id;
  final int quizId;
  final String? userId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int? score;
  final int? totalQuestions;
  
  // NEW FIELDS for progress tracking
  final int currentQuestionIndex;
  final Map<int, String> userAnswers; // {questionIndex: "A"/"B"/"C"/"D"}
  final DateTime? lastUpdatedAt;

  const QuizSession({
    this.id,
    required this.quizId,
    this.userId,
    required this.startedAt,
    this.completedAt,
    this.score,
    this.totalQuestions,
    this.currentQuestionIndex = 0,
    this.userAnswers = const {},
    this.lastUpdatedAt,
  });

  /// Create a QuizSession from a Map (database row)
  factory QuizSession.fromMap(Map<String, dynamic> map) {
    // Parse userAnswers from JSON string
    Map<int, String> parsedAnswers = {};
    final answersString = map['userAnswers'] as String?;
    if (answersString != null && answersString.isNotEmpty && answersString != '{}') {
      try {
        final decoded = jsonDecode(answersString) as Map<String, dynamic>;
        parsedAnswers = decoded.map(
          (key, value) => MapEntry(int.parse(key), value.toString()),
        );
      } catch (e) {
        // If parsing fails, return empty map
        parsedAnswers = {};
      }
    }
    
    return QuizSession(
      id: map['id'] as int?,
      quizId: map['quizId'] as int,
      userId: map['userId'] as String?,
      startedAt: DateTime.parse(map['startedAt'] as String),
      completedAt: map['completedAt'] != null 
          ? DateTime.parse(map['completedAt'] as String) 
          : null,
      score: map['score'] as int?,
      totalQuestions: map['totalQuestions'] as int?,
      currentQuestionIndex: map['currentQuestionIndex'] as int? ?? 0,
      userAnswers: parsedAnswers,
      lastUpdatedAt: map['lastUpdatedAt'] != null
          ? DateTime.parse(map['lastUpdatedAt'] as String)
          : null,
    );
  }

  /// Convert QuizSession to a Map (for database insertion)
  Map<String, dynamic> toMap() {
    // Convert userAnswers map to JSON string
    final answersJson = jsonEncode(
      userAnswers.map((key, value) => MapEntry(key.toString(), value)),
    );
    
    return {
      'id': id,
      'quizId': quizId,
      'userId': userId,
      'startedAt': startedAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'score': score,
      'totalQuestions': totalQuestions,
      'currentQuestionIndex': currentQuestionIndex,
      'userAnswers': answersJson,
      'lastUpdatedAt': lastUpdatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  /// Create a copy of this QuizSession with updated fields
  QuizSession copyWith({
    int? id,
    int? quizId,
    String? userId,
    DateTime? startedAt,
    DateTime? completedAt,
    int? score,
    int? totalQuestions,
    int? currentQuestionIndex,
    Map<int, String>? userAnswers,
    DateTime? lastUpdatedAt,
  }) {
    return QuizSession(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      userId: userId ?? this.userId,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      score: score ?? this.score,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      userAnswers: userAnswers ?? this.userAnswers,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }
  
  // =====================================================
  // HELPER METHODS
  // =====================================================
  
  /// Check if session is in progress (not completed)
  bool get isInProgress => completedAt == null;
  
  /// Check if session is completed
  bool get isCompleted => completedAt != null;
  
  /// Check if session has saved answers
  bool get hasProgress => userAnswers.isNotEmpty;
  
  /// Get number of answered questions
  int get answeredQuestionsCount => userAnswers.length;
  
  /// Get completion percentage (0-100)
  double get completionPercentage {
    if (totalQuestions == null || totalQuestions == 0) return 0.0;
    return (userAnswers.length / totalQuestions!) * 100;
  }
  
  /// Get formatted completion percentage string
  String get completionPercentageString {
    return '${completionPercentage.toStringAsFixed(0)}%';
  }
  
  /// Check if all questions have been answered
  bool get isAllAnswered {
    if (totalQuestions == null) return false;
    return userAnswers.length >= totalQuestions!;
  }
  
  /// Get time elapsed since session started
  Duration get timeElapsed {
    final endTime = completedAt ?? DateTime.now();
    return endTime.difference(startedAt);
  }
  
  /// Get formatted time elapsed string
  String get formattedTimeElapsed {
    final duration = timeElapsed;
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  @override
  String toString() {
    return 'QuizSession(id: $id, quizId: $quizId, userId: $userId, '
        'currentQuestionIndex: $currentQuestionIndex, '
        'answeredCount: ${userAnswers.length}/$totalQuestions, '
        'completed: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuizSession &&
        other.id == id &&
        other.quizId == quizId &&
        other.userId == userId &&
        other.startedAt == startedAt &&
        other.completedAt == completedAt &&
        other.score == score &&
        other.totalQuestions == totalQuestions &&
        other.currentQuestionIndex == currentQuestionIndex &&
        other.lastUpdatedAt == lastUpdatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        quizId.hashCode ^
        userId.hashCode ^
        startedAt.hashCode ^
        completedAt.hashCode ^
        score.hashCode ^
        totalQuestions.hashCode ^
        currentQuestionIndex.hashCode ^
        lastUpdatedAt.hashCode;
  }
}


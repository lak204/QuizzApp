/// Question model representing a single quiz question
class Question {
  final int? id;
  final int? quizId; // Can be null when creating questions before quiz is saved
  final String questionText;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctAnswer;
  final String? explanation; // Optional explanation for the correct answer

  const Question({
    this.id,
    this.quizId,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctAnswer,
    this.explanation,
  });

  /// Create a Question from a Map (database row)
  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map['id'] as int?,
      quizId: map['quizId'] as int?,
      questionText: map['questionText'] as String,
      optionA: map['optionA'] as String,
      optionB: map['optionB'] as String,
      optionC: map['optionC'] as String,
      optionD: map['optionD'] as String,
      correctAnswer: map['correctAnswer'] as String,
      explanation: map['explanation'] as String?,
    );
  }

  /// Convert Question to a Map (for database insertion)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'quizId': quizId,
      'questionText': questionText,
      'optionA': optionA,
      'optionB': optionB,
      'optionC': optionC,
      'optionD': optionD,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
    };
  }

  /// Create a Question from JSON
  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as int?,
      quizId: json['quizId'] as int,
      questionText: json['questionText'] as String,
      optionA: json['optionA'] as String,
      optionB: json['optionB'] as String,
      optionC: json['optionC'] as String,
      optionD: json['optionD'] as String,
      correctAnswer: json['correctAnswer'] as String,
      explanation: json['explanation'] as String?,
    );
  }

  /// Convert Question to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quizId': quizId,
      'questionText': questionText,
      'optionA': optionA,
      'optionB': optionB,
      'optionC': optionC,
      'optionD': optionD,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
    };
  }

  /// Create a copy of this Question with updated fields
  Question copyWith({
    int? id,
    int? quizId,
    String? questionText,
    String? optionA,
    String? optionB,
    String? optionC,
    String? optionD,
    String? correctAnswer,
    String? explanation,
  }) {
    return Question(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      questionText: questionText ?? this.questionText,
      optionA: optionA ?? this.optionA,
      optionB: optionB ?? this.optionB,
      optionC: optionC ?? this.optionC,
      optionD: optionD ?? this.optionD,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
    );
  }

  /// Get all options as a list
  List<String> get options => [optionA, optionB, optionC, optionD];

  /// Get the correct option text
  String get correctOptionText {
    switch (correctAnswer.toUpperCase()) {
      case 'A':
        return optionA;
      case 'B':
        return optionB;
      case 'C':
        return optionC;
      case 'D':
        return optionD;
      default:
        return '';
    }
  }

  /// Validate if the correct answer is valid (A, B, C, or D)
  bool get isValidCorrectAnswer {
    return ['A', 'B', 'C', 'D'].contains(correctAnswer.toUpperCase());
  }

  @override
  String toString() {
    return 'Question(id: $id, quizId: $quizId, questionText: $questionText, correctAnswer: $correctAnswer)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Question &&
        other.id == id &&
        other.quizId == quizId &&
        other.questionText == questionText &&
        other.optionA == optionA &&
        other.optionB == optionB &&
        other.optionC == optionC &&
        other.optionD == optionD &&
        other.correctAnswer == correctAnswer &&
        other.explanation == explanation;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        quizId.hashCode ^
        questionText.hashCode ^
        optionA.hashCode ^
        optionB.hashCode ^
        optionC.hashCode ^
        optionD.hashCode ^
        correctAnswer.hashCode ^
        explanation.hashCode;
  }
}

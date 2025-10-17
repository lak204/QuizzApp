import 'question_model.dart';

class QuizModel {
  final String id;
  final String title;
  final String category;
  final String? description;
  final List<QuestionModel> questions;
  final int score;
  final bool isCompleted;
  final DateTime? startedAt;
  final DateTime? completedAt;

  QuizModel({
    required this.id,
    required this.title,
    required this.category,
    this.description,
    required this.questions,
    this.score = 0,
    this.isCompleted = false,
    this.startedAt,
    this.completedAt,
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      description: json['description'] as String?,
      questions: (json['questions'] as List)
          .map((q) => QuestionModel.fromJson(q as Map<String, dynamic>))
          .toList(),
      score: json['score'] as int? ?? 0,
      isCompleted: json['isCompleted'] as bool? ?? false,
      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'questions': questions.map((q) => q.toJson()).toList(),
      'score': score,
      'isCompleted': isCompleted,
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  QuizModel copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    List<QuestionModel>? questions,
    int? score,
    bool? isCompleted,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return QuizModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      questions: questions ?? this.questions,
      score: score ?? this.score,
      isCompleted: isCompleted ?? this.isCompleted,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

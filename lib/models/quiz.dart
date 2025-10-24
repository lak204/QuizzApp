/// Quiz model representing a collection of questions
class Quiz {
  final int? id;
  final String title;
  final String? description;
  final String? category;
  final String? difficulty;
  final DateTime importedAt;
  final int questionCount;
  final String? creatorId; // User ID của người tạo quiz
  final bool isPublic; // Quiz công khai (mọi người thấy) hay private (chỉ creator thấy)
  final List<String> tags; // Tags tự do do người dùng nhập

  const Quiz({
    this.id,
    required this.title,
    this.description,
    this.category,
    this.difficulty,
    required this.importedAt,
    required this.questionCount,
    this.creatorId,
    this.isPublic = false,
    this.tags = const [],
  });

  /// Create a Quiz from a Map (database row)
  factory Quiz.fromMap(Map<String, dynamic> map) {
    // Parse tags từ string (comma-separated) hoặc list
    List<String> parsedTags = [];
    if (map['tags'] != null) {
      if (map['tags'] is String) {
        parsedTags = (map['tags'] as String)
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      } else if (map['tags'] is List) {
        parsedTags = List<String>.from(map['tags']);
      }
    }
    
    return Quiz(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      category: map['category'] as String?,
      difficulty: map['difficulty'] as String?,
      importedAt: DateTime.parse(map['importedAt'] as String),
      questionCount: map['questionCount'] as int? ?? 0,
      creatorId: map['creatorId'] as String?,
      isPublic: (map['isPublic'] as int?) == 1,
      tags: parsedTags,
    );
  }

  /// Convert Quiz to a Map (for database insertion)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'importedAt': importedAt.toIso8601String(),
      'creatorId': creatorId,
      'isPublic': isPublic ? 1 : 0,
      'tags': tags.join(','), // Lưu dưới dạng comma-separated string cho SQLite
    };
  }

  /// Create a Quiz from JSON
  factory Quiz.fromJson(Map<String, dynamic> json) {
    // Parse tags từ JSON (có thể là array hoặc string)
    List<String> parsedTags = [];
    if (json['tags'] != null) {
      if (json['tags'] is List) {
        parsedTags = List<String>.from(json['tags']);
      } else if (json['tags'] is String) {
        parsedTags = (json['tags'] as String)
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
    }
    
    return Quiz(
      id: json['id'] as int?,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] as String?,
      difficulty: json['difficulty'] as String?,
      importedAt: DateTime.parse(json['importedAt'] as String),
      questionCount: json['questionCount'] as int? ?? 0,
      creatorId: json['creatorId'] as String?,
      isPublic: json['isPublic'] as bool? ?? false,
      tags: parsedTags,
    );
  }

  /// Convert Quiz to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'importedAt': importedAt.toIso8601String(),
      'questionCount': questionCount,
      'creatorId': creatorId,
      'isPublic': isPublic,
      'tags': tags, // JSON hỗ trợ array trực tiếp
    };
  }

  /// Create a copy of this Quiz with updated fields
  Quiz copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? difficulty,
    DateTime? importedAt,
    int? questionCount,
    String? creatorId,
    bool? isPublic,
    List<String>? tags,
  }) {
    return Quiz(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      importedAt: importedAt ?? this.importedAt,
      questionCount: questionCount ?? this.questionCount,
      creatorId: creatorId ?? this.creatorId,
      isPublic: isPublic ?? this.isPublic,
      tags: tags ?? this.tags,
    );
  }

  @override
  String toString() {
    return 'Quiz(id: $id, title: $title, description: $description, category: $category, difficulty: $difficulty, importedAt: $importedAt, questionCount: $questionCount, creatorId: $creatorId, isPublic: $isPublic, tags: $tags)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    // Helper để so sánh lists
    bool listEquals(List a, List b) {
      if (a.length != b.length) return false;
      for (int i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return false;
      }
      return true;
    }
    
    return other is Quiz &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.category == category &&
        other.difficulty == difficulty &&
        other.importedAt == importedAt &&
        other.questionCount == questionCount &&
        other.creatorId == creatorId &&
        other.isPublic == isPublic &&
        listEquals(other.tags, tags);
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        category.hashCode ^
        difficulty.hashCode ^
        importedAt.hashCode ^
        questionCount.hashCode ^
        creatorId.hashCode ^
        isPublic.hashCode ^
        tags.fold(0, (prev, element) => prev ^ element.hashCode);
  }
}

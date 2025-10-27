/// User model representing user profile information
class User {
  final String id;
  final String email;
  final String? displayName;
  final String? phoneNumber;
  final String? avatarUrl;
  final String? bio;
  final DateTime createdAt;
  final DateTime? lastSignInAt;
  final Map<String, dynamic>? metadata;

  const User({
    required this.id,
    required this.email,
    this.displayName,
    this.phoneNumber,
    this.avatarUrl,
    this.bio,
    required this.createdAt,
    this.lastSignInAt,
    this.metadata,
  });

  /// Create a User from Supabase User object
  factory User.fromSupabaseUser(dynamic supabaseUser) {
    return User(
      id: supabaseUser.id as String,
      email: supabaseUser.email as String,
      displayName: supabaseUser.userMetadata?['display_name'] as String?,
      phoneNumber: supabaseUser.userMetadata?['phone_number'] as String?,
      avatarUrl: supabaseUser.userMetadata?['avatar_url'] as String?,
      bio: supabaseUser.userMetadata?['bio'] as String?,
      createdAt: DateTime.parse(supabaseUser.createdAt as String),
      lastSignInAt: supabaseUser.lastSignInAt != null 
          ? DateTime.parse(supabaseUser.lastSignInAt as String)
          : null,
      metadata: supabaseUser.userMetadata as Map<String, dynamic>?,
    );
  }

  /// Create a User from a Map (for local storage)
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      email: map['email'] as String,
      displayName: map['displayName'] as String?,
      phoneNumber: map['phoneNumber'] as String?,
      avatarUrl: map['avatarUrl'] as String?,
      bio: map['bio'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastSignInAt: map['lastSignInAt'] != null 
          ? DateTime.parse(map['lastSignInAt'] as String)
          : null,
      metadata: map['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convert User to a Map (for local storage)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'createdAt': createdAt.toIso8601String(),
      'lastSignInAt': lastSignInAt?.toIso8601String(),
      'metadata': metadata,
    };
  }

  /// Create a User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      bio: json['bio'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastSignInAt: json['lastSignInAt'] != null 
          ? DateTime.parse(json['lastSignInAt'] as String)
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'createdAt': createdAt.toIso8601String(),
      'lastSignInAt': lastSignInAt?.toIso8601String(),
      'metadata': metadata,
    };
  }

  /// Create a copy of this User with updated fields
  User copyWith({
    String? id,
    String? email,
    String? displayName,
    String? phoneNumber,
    String? avatarUrl,
    String? bio,
    DateTime? createdAt,
    DateTime? lastSignInAt,
    Map<String, dynamic>? metadata,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      lastSignInAt: lastSignInAt ?? this.lastSignInAt,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Get user's display name or fallback to email
  String get displayNameOrEmail => displayName ?? email;

  /// Get user's initials for avatar fallback
  String get initials {
    if (displayName != null && displayName!.isNotEmpty) {
      final names = displayName!.split(' ');
      if (names.length >= 2) {
        return '${names[0][0]}${names[1][0]}'.toUpperCase();
      }
      return names[0][0].toUpperCase();
    }
    
    // Fallback to email initials
    final emailParts = email.split('@');
    if (emailParts.isNotEmpty) {
      return emailParts[0][0].toUpperCase();
    }
    
    return 'U';
  }

  /// Get account age in days
  int get accountAgeInDays {
    final now = DateTime.now();
    return now.difference(createdAt).inDays;
  }

  /// Get formatted account age
  String get formattedAccountAge {
    final days = accountAgeInDays;
    if (days < 30) {
      return '$days day${days == 1 ? '' : 's'}';
    } else if (days < 365) {
      final months = (days / 30).floor();
      return '$months month${months == 1 ? '' : 's'}';
    } else {
      final years = (days / 365).floor();
      return '$years year${years == 1 ? '' : 's'}';
    }
  }

  /// Check if user has avatar
  bool get hasAvatar => avatarUrl != null && avatarUrl!.isNotEmpty;

  @override
  String toString() {
    return 'User(id: $id, email: $email, displayName: $displayName, bio: $bio, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.email == email &&
        other.displayName == displayName &&
        other.phoneNumber == phoneNumber &&
        other.avatarUrl == avatarUrl &&
        other.bio == bio &&
        other.createdAt == createdAt &&
        other.lastSignInAt == lastSignInAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        email.hashCode ^
        displayName.hashCode ^
        phoneNumber.hashCode ^
        avatarUrl.hashCode ^
        bio.hashCode ^
        createdAt.hashCode ^
        lastSignInAt.hashCode;
  }
}

/// User statistics model for profile display
class UserStatistics {
  final int totalQuizzesCreated;
  final int totalQuizzesTaken;
  final double averageScore;
  final int totalQuestionsAnswered;
  final int correctAnswers;

  const UserStatistics({
    required this.totalQuizzesCreated,
    required this.totalQuizzesTaken,
    required this.averageScore,
    required this.totalQuestionsAnswered,
    required this.correctAnswers,
  });

  /// Create UserStatistics from a Map
  factory UserStatistics.fromMap(Map<String, dynamic> map) {
    return UserStatistics(
      totalQuizzesCreated: map['totalQuizzesCreated'] as int? ?? 0,
      totalQuizzesTaken: map['totalQuizzesTaken'] as int? ?? 0,
      averageScore: (map['averageScore'] as num?)?.toDouble() ?? 0.0,
      totalQuestionsAnswered: map['totalQuestionsAnswered'] as int? ?? 0,
      correctAnswers: map['correctAnswers'] as int? ?? 0,
    );
  }

  /// Convert UserStatistics to a Map
  Map<String, dynamic> toMap() {
    return {
      'totalQuizzesCreated': totalQuizzesCreated,
      'totalQuizzesTaken': totalQuizzesTaken,
      'averageScore': averageScore,
      'totalQuestionsAnswered': totalQuestionsAnswered,
      'correctAnswers': correctAnswers,
    };
  }

  /// Get accuracy percentage
  double get accuracyPercentage {
    if (totalQuestionsAnswered == 0) return 0.0;
    return (correctAnswers / totalQuestionsAnswered) * 100;
  }

  /// Get formatted accuracy percentage
  String get formattedAccuracy {
    return '${accuracyPercentage.toStringAsFixed(1)}%';
  }

  /// Get formatted average score
  String get formattedAverageScore {
    return '${averageScore.toStringAsFixed(1)}%';
  }

  @override
  String toString() {
    return 'UserStatistics(totalQuizzesCreated: $totalQuizzesCreated, totalQuizzesTaken: $totalQuizzesTaken, averageScore: $averageScore)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserStatistics &&
        other.totalQuizzesCreated == totalQuizzesCreated &&
        other.totalQuizzesTaken == totalQuizzesTaken &&
        other.averageScore == averageScore &&
        other.totalQuestionsAnswered == totalQuestionsAnswered &&
        other.correctAnswers == correctAnswers;
  }

  @override
  int get hashCode {
    return totalQuizzesCreated.hashCode ^
        totalQuizzesTaken.hashCode ^
        averageScore.hashCode ^
        totalQuestionsAnswered.hashCode ^
        correctAnswers.hashCode;
  }
}

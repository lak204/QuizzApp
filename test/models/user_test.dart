import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/models/user.dart';

void main() {
  group('User Model Tests', () {
    test('should create User from valid data', () {
      // Arrange
      final user = User(
        id: 'test-id',
        email: 'test@example.com',
        displayName: 'Test User',
        avatarUrl: 'https://example.com/avatar.jpg',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        lastSignInAt: DateTime.parse('2023-01-02T00:00:00.000Z'),
        metadata: {'key': 'value'},
      );

      // Act & Assert
      expect(user.id, 'test-id');
      expect(user.email, 'test@example.com');
      expect(user.displayName, 'Test User');
      expect(user.avatarUrl, 'https://example.com/avatar.jpg');
      expect(user.createdAt, DateTime.parse('2023-01-01T00:00:00.000Z'));
      expect(user.lastSignInAt, DateTime.parse('2023-01-02T00:00:00.000Z'));
      expect(user.metadata, {'key': 'value'});
    });

    test('should create User from Map', () {
      // Arrange
      final map = {
        'id': 'test-id',
        'email': 'test@example.com',
        'displayName': 'Test User',
        'avatarUrl': 'https://example.com/avatar.jpg',
        'createdAt': '2023-01-01T00:00:00.000Z',
        'lastSignInAt': '2023-01-02T00:00:00.000Z',
        'metadata': {'key': 'value'},
      };

      // Act
      final user = User.fromMap(map);

      // Assert
      expect(user.id, 'test-id');
      expect(user.email, 'test@example.com');
      expect(user.displayName, 'Test User');
      expect(user.avatarUrl, 'https://example.com/avatar.jpg');
      expect(user.createdAt, DateTime.parse('2023-01-01T00:00:00.000Z'));
      expect(user.lastSignInAt, DateTime.parse('2023-01-02T00:00:00.000Z'));
      expect(user.metadata, {'key': 'value'});
    });

    test('should convert User to Map', () {
      // Arrange
      final user = User(
        id: 'test-id',
        email: 'test@example.com',
        displayName: 'Test User',
        avatarUrl: 'https://example.com/avatar.jpg',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        lastSignInAt: DateTime.parse('2023-01-02T00:00:00.000Z'),
        metadata: {'key': 'value'},
      );

      // Act
      final map = user.toMap();

      // Assert
      expect(map['id'], 'test-id');
      expect(map['email'], 'test@example.com');
      expect(map['displayName'], 'Test User');
      expect(map['avatarUrl'], 'https://example.com/avatar.jpg');
      expect(map['createdAt'], '2023-01-01T00:00:00.000Z');
      expect(map['lastSignInAt'], '2023-01-02T00:00:00.000Z');
      expect(map['metadata'], {'key': 'value'});
    });

    test('should create User from JSON', () {
      // Arrange
      final json = {
        'id': 'test-id',
        'email': 'test@example.com',
        'displayName': 'Test User',
        'avatarUrl': 'https://example.com/avatar.jpg',
        'createdAt': '2023-01-01T00:00:00.000Z',
        'lastSignInAt': '2023-01-02T00:00:00.000Z',
        'metadata': {'key': 'value'},
      };

      // Act
      final user = User.fromJson(json);

      // Assert
      expect(user.id, 'test-id');
      expect(user.email, 'test@example.com');
      expect(user.displayName, 'Test User');
      expect(user.avatarUrl, 'https://example.com/avatar.jpg');
      expect(user.createdAt, DateTime.parse('2023-01-01T00:00:00.000Z'));
      expect(user.lastSignInAt, DateTime.parse('2023-01-02T00:00:00.000Z'));
      expect(user.metadata, {'key': 'value'});
    });

    test('should convert User to JSON', () {
      // Arrange
      final user = User(
        id: 'test-id',
        email: 'test@example.com',
        displayName: 'Test User',
        avatarUrl: 'https://example.com/avatar.jpg',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        lastSignInAt: DateTime.parse('2023-01-02T00:00:00.000Z'),
        metadata: {'key': 'value'},
      );

      // Act
      final json = user.toJson();

      // Assert
      expect(json['id'], 'test-id');
      expect(json['email'], 'test@example.com');
      expect(json['displayName'], 'Test User');
      expect(json['avatarUrl'], 'https://example.com/avatar.jpg');
      expect(json['createdAt'], '2023-01-01T00:00:00.000Z');
      expect(json['lastSignInAt'], '2023-01-02T00:00:00.000Z');
      expect(json['metadata'], {'key': 'value'});
    });

    test('should create copy with updated fields', () {
      // Arrange
      final originalUser = User(
        id: 'test-id',
        email: 'test@example.com',
        displayName: 'Test User',
        avatarUrl: 'https://example.com/avatar.jpg',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        lastSignInAt: DateTime.parse('2023-01-02T00:00:00.000Z'),
        metadata: {'key': 'value'},
      );

      // Act
      final updatedUser = originalUser.copyWith(
        displayName: 'Updated User',
        avatarUrl: 'https://example.com/new-avatar.jpg',
      );

      // Assert
      expect(updatedUser.id, 'test-id');
      expect(updatedUser.email, 'test@example.com');
      expect(updatedUser.displayName, 'Updated User');
      expect(updatedUser.avatarUrl, 'https://example.com/new-avatar.jpg');
      expect(updatedUser.createdAt, DateTime.parse('2023-01-01T00:00:00.000Z'));
      expect(updatedUser.lastSignInAt, DateTime.parse('2023-01-02T00:00:00.000Z'));
      expect(updatedUser.metadata, {'key': 'value'});
    });

    test('should return display name or email fallback', () {
      // Arrange
      final userWithDisplayName = User(
        id: 'test-id',
        email: 'test@example.com',
        displayName: 'Test User',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      final userWithoutDisplayName = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      // Act & Assert
      expect(userWithDisplayName.displayNameOrEmail, 'Test User');
      expect(userWithoutDisplayName.displayNameOrEmail, 'test@example.com');
    });

    test('should generate correct initials', () {
      // Arrange
      final userWithFullName = User(
        id: 'test-id',
        email: 'test@example.com',
        displayName: 'John Doe',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      final userWithSingleName = User(
        id: 'test-id',
        email: 'test@example.com',
        displayName: 'John',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      final userWithoutDisplayName = User(
        id: 'test-id',
        email: 'john@example.com',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      // Act & Assert
      expect(userWithFullName.initials, 'JD');
      expect(userWithSingleName.initials, 'J');
      expect(userWithoutDisplayName.initials, 'J');
    });

    test('should calculate account age correctly', () {
      // Arrange
      final now = DateTime.now();
      final oneDayAgo = now.subtract(const Duration(days: 1));
      final oneMonthAgo = now.subtract(const Duration(days: 30));
      final oneYearAgo = now.subtract(const Duration(days: 365));

      final userOneDay = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: oneDayAgo,
      );

      final userOneMonth = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: oneMonthAgo,
      );

      final userOneYear = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: oneYearAgo,
      );

      // Act & Assert
      expect(userOneDay.accountAgeInDays, 1);
      expect(userOneMonth.accountAgeInDays, 30);
      expect(userOneYear.accountAgeInDays, 365);
    });

    test('should format account age correctly', () {
      // Arrange
      final now = DateTime.now();
      final oneDayAgo = now.subtract(const Duration(days: 1));
      final twoDaysAgo = now.subtract(const Duration(days: 2));
      final oneMonthAgo = now.subtract(const Duration(days: 30));
      final twoMonthsAgo = now.subtract(const Duration(days: 60));
      final oneYearAgo = now.subtract(const Duration(days: 365));
      final twoYearsAgo = now.subtract(const Duration(days: 730));

      final userOneDay = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: oneDayAgo,
      );

      final userTwoDays = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: twoDaysAgo,
      );

      final userOneMonth = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: oneMonthAgo,
      );

      final userTwoMonths = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: twoMonthsAgo,
      );

      final userOneYear = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: oneYearAgo,
      );

      final userTwoYears = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: twoYearsAgo,
      );

      // Act & Assert
      expect(userOneDay.formattedAccountAge, '1 day');
      expect(userTwoDays.formattedAccountAge, '2 days');
      expect(userOneMonth.formattedAccountAge, '1 month');
      expect(userTwoMonths.formattedAccountAge, '2 months');
      expect(userOneYear.formattedAccountAge, '1 year');
      expect(userTwoYears.formattedAccountAge, '2 years');
    });

    test('should check if user has avatar', () {
      // Arrange
      final userWithAvatar = User(
        id: 'test-id',
        email: 'test@example.com',
        avatarUrl: 'https://example.com/avatar.jpg',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      final userWithoutAvatar = User(
        id: 'test-id',
        email: 'test@example.com',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      final userWithEmptyAvatar = User(
        id: 'test-id',
        email: 'test@example.com',
        avatarUrl: '',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      // Act & Assert
      expect(userWithAvatar.hasAvatar, true);
      expect(userWithoutAvatar.hasAvatar, false);
      expect(userWithEmptyAvatar.hasAvatar, false);
    });

    test('should implement equality correctly', () {
      // Arrange
      final user1 = User(
        id: 'test-id',
        email: 'test@example.com',
        displayName: 'Test User',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      final user2 = User(
        id: 'test-id',
        email: 'test@example.com',
        displayName: 'Test User',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      final user3 = User(
        id: 'different-id',
        email: 'test@example.com',
        displayName: 'Test User',
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      // Act & Assert
      expect(user1, equals(user2));
      expect(user1, isNot(equals(user3)));
      expect(user1.hashCode, equals(user2.hashCode));
    });
  });

  group('UserStatistics Model Tests', () {
    test('should create UserStatistics from valid data', () {
      // Arrange
      const statistics = UserStatistics(
        totalQuizzesCreated: 5,
        totalQuizzesTaken: 10,
        averageScore: 85.5,
        totalQuestionsAnswered: 100,
        correctAnswers: 85,
      );

      // Act & Assert
      expect(statistics.totalQuizzesCreated, 5);
      expect(statistics.totalQuizzesTaken, 10);
      expect(statistics.averageScore, 85.5);
      expect(statistics.totalQuestionsAnswered, 100);
      expect(statistics.correctAnswers, 85);
    });

    test('should create UserStatistics from Map', () {
      // Arrange
      final map = {
        'totalQuizzesCreated': 5,
        'totalQuizzesTaken': 10,
        'averageScore': 85.5,
        'totalQuestionsAnswered': 100,
        'correctAnswers': 85,
      };

      // Act
      final statistics = UserStatistics.fromMap(map);

      // Assert
      expect(statistics.totalQuizzesCreated, 5);
      expect(statistics.totalQuizzesTaken, 10);
      expect(statistics.averageScore, 85.5);
      expect(statistics.totalQuestionsAnswered, 100);
      expect(statistics.correctAnswers, 85);
    });

    test('should convert UserStatistics to Map', () {
      // Arrange
      const statistics = UserStatistics(
        totalQuizzesCreated: 5,
        totalQuizzesTaken: 10,
        averageScore: 85.5,
        totalQuestionsAnswered: 100,
        correctAnswers: 85,
      );

      // Act
      final map = statistics.toMap();

      // Assert
      expect(map['totalQuizzesCreated'], 5);
      expect(map['totalQuizzesTaken'], 10);
      expect(map['averageScore'], 85.5);
      expect(map['totalQuestionsAnswered'], 100);
      expect(map['correctAnswers'], 85);
    });

    test('should calculate accuracy percentage correctly', () {
      // Arrange
      const statistics = UserStatistics(
        totalQuizzesCreated: 0,
        totalQuizzesTaken: 0,
        averageScore: 0.0,
        totalQuestionsAnswered: 100,
        correctAnswers: 85,
      );

      const statisticsZeroQuestions = UserStatistics(
        totalQuizzesCreated: 0,
        totalQuizzesTaken: 0,
        averageScore: 0.0,
        totalQuestionsAnswered: 0,
        correctAnswers: 0,
      );

      // Act & Assert
      expect(statistics.accuracyPercentage, 85.0);
      expect(statisticsZeroQuestions.accuracyPercentage, 0.0);
    });

    test('should format accuracy percentage correctly', () {
      // Arrange
      const statistics = UserStatistics(
        totalQuizzesCreated: 0,
        totalQuizzesTaken: 0,
        averageScore: 0.0,
        totalQuestionsAnswered: 100,
        correctAnswers: 85,
      );

      // Act & Assert
      expect(statistics.formattedAccuracy, '85.0%');
    });

    test('should format average score correctly', () {
      // Arrange
      const statistics = UserStatistics(
        totalQuizzesCreated: 0,
        totalQuizzesTaken: 0,
        averageScore: 85.5,
        totalQuestionsAnswered: 0,
        correctAnswers: 0,
      );

      // Act & Assert
      expect(statistics.formattedAverageScore, '85.5%');
    });

    test('should implement equality correctly', () {
      // Arrange
      const statistics1 = UserStatistics(
        totalQuizzesCreated: 5,
        totalQuizzesTaken: 10,
        averageScore: 85.5,
        totalQuestionsAnswered: 100,
        correctAnswers: 85,
      );

      const statistics2 = UserStatistics(
        totalQuizzesCreated: 5,
        totalQuizzesTaken: 10,
        averageScore: 85.5,
        totalQuestionsAnswered: 100,
        correctAnswers: 85,
      );

      const statistics3 = UserStatistics(
        totalQuizzesCreated: 6,
        totalQuizzesTaken: 10,
        averageScore: 85.5,
        totalQuestionsAnswered: 100,
        correctAnswers: 85,
      );

      // Act & Assert
      expect(statistics1, equals(statistics2));
      expect(statistics1, isNot(equals(statistics3)));
      expect(statistics1.hashCode, equals(statistics2.hashCode));
    });
  });
}

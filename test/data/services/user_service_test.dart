import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:simple_quiz_app/data/services/user_service.dart';
import 'package:simple_quiz_app/data/services/supabase_service.dart';
import 'package:simple_quiz_app/data/local/database_helper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'user_service_test.mocks.dart';

@GenerateMocks([SupabaseService, DatabaseHelper, User, Database])
void main() {
  group('UserService Tests', () {
    late UserService userService;
    late MockSupabaseService mockSupabaseService;
    late MockDatabaseHelper mockDatabaseHelper;
    late MockUser mockSupabaseUser;

    setUp(() {
      mockSupabaseService = MockSupabaseService();
      mockDatabaseHelper = MockDatabaseHelper();
      mockSupabaseUser = MockUser();
      userService = UserService(
        supabaseService: mockSupabaseService,
        databaseHelper: mockDatabaseHelper,
      );
    });

    group('getCurrentUserProfile', () {
      test('should return User when Supabase user exists', () async {
        // Arrange
        when(mockSupabaseService.currentUser).thenReturn(mockSupabaseUser);
        when(mockSupabaseUser.id).thenReturn('test-id');
        when(mockSupabaseUser.email).thenReturn('test@example.com');
        when(mockSupabaseUser.userMetadata).thenReturn({
          'display_name': 'Test User',
          'avatar_url': 'https://example.com/avatar.jpg',
        });
        when(mockSupabaseUser.createdAt).thenReturn('2023-01-01T00:00:00.000Z');
        when(mockSupabaseUser.lastSignInAt).thenReturn('2023-01-02T00:00:00.000Z');

        // Act
        final result = await userService.getCurrentUserProfile();

        // Assert
        expect(result, isNotNull);
        expect(result!.id, 'test-id');
        expect(result.email, 'test@example.com');
        expect(result.displayName, 'Test User');
        expect(result.avatarUrl, 'https://example.com/avatar.jpg');
        expect(result.createdAt, DateTime.parse('2023-01-01T00:00:00.000Z'));
        expect(result.lastSignInAt, DateTime.parse('2023-01-02T00:00:00.000Z'));
      });

      test('should return null when no Supabase user exists', () async {
        // Arrange
        when(mockSupabaseService.currentUser).thenReturn(null);

        // Act
        final result = await userService.getCurrentUserProfile();

        // Assert
        expect(result, isNull);
      });

      test('should return null when exception occurs', () async {
        // Arrange
        when(mockSupabaseService.currentUser).thenThrow(Exception('Test error'));

        // Act
        final result = await userService.getCurrentUserProfile();

        // Assert
        expect(result, isNull);
      });
    });

    group('getUserStatistics', () {
      test('should return UserStatistics with correct data', () async {
        // Arrange
        final mockDatabase = MockDatabase();
        when(mockDatabaseHelper.database).thenAnswer((_) async => mockDatabase);
        when(mockDatabase.rawQuery('SELECT COUNT(*) as count FROM quizzes'))
            .thenAnswer((_) async => [{'count': 5}]);

        // Act
        final result = await userService.getUserStatistics();

        // Assert
        expect(result.totalQuizzesCreated, 5);
        expect(result.totalQuizzesTaken, 0); // Placeholder value
        expect(result.averageScore, 0.0); // Placeholder value
        expect(result.totalQuestionsAnswered, 0); // Placeholder value
        expect(result.correctAnswers, 0); // Placeholder value
      });

      test('should return default statistics when exception occurs', () async {
        // Arrange
        when(mockDatabaseHelper.database).thenThrow(Exception('Test error'));

        // Act
        final result = await userService.getUserStatistics();

        // Assert
        expect(result.totalQuizzesCreated, 0);
        expect(result.totalQuizzesTaken, 0);
        expect(result.averageScore, 0.0);
        expect(result.totalQuestionsAnswered, 0);
        expect(result.correctAnswers, 0);
      });
    });

    group('updateUserProfile', () {
      test('should return true when profile update succeeds', () async {
        // Arrange
        when(mockSupabaseService.currentUser).thenReturn(mockSupabaseUser);
        when(mockSupabaseService.updateUserMetadata(any))
            .thenAnswer((_) async => {});

        // Act
        final result = await userService.updateUserProfile(
          displayName: 'Updated Name',
          avatarUrl: 'https://example.com/new-avatar.jpg',
        );

        // Assert
        expect(result, true);
        verify(mockSupabaseService.updateUserMetadata({
          'display_name': 'Updated Name',
          'avatar_url': 'https://example.com/new-avatar.jpg',
        })).called(1);
      });

      test('should return false when no current user', () async {
        // Arrange
        when(mockSupabaseService.currentUser).thenReturn(null);

        // Act
        final result = await userService.updateUserProfile(
          displayName: 'Updated Name',
        );

        // Assert
        expect(result, false);
        verifyNever(mockSupabaseService.updateUserMetadata(any));
      });

      test('should return false when exception occurs', () async {
        // Arrange
        when(mockSupabaseService.currentUser).thenReturn(mockSupabaseUser);
        when(mockSupabaseService.updateUserMetadata(any))
            .thenThrow(Exception('Test error'));

        // Act
        final result = await userService.updateUserProfile(
          displayName: 'Updated Name',
        );

        // Assert
        expect(result, false);
      });

      test('should handle empty metadata gracefully', () async {
        // Arrange
        when(mockSupabaseService.currentUser).thenReturn(mockSupabaseUser);

        // Act
        final result = await userService.updateUserProfile();

        // Assert
        expect(result, true);
        verifyNever(mockSupabaseService.updateUserMetadata(any));
      });
    });

    group('Authentication Properties', () {
      test('should return correct authentication status', () {
        // Arrange
        when(mockSupabaseService.isAuthenticated).thenReturn(true);

        // Act
        final result = userService.isAuthenticated;

        // Assert
        expect(result, true);
      });

      test('should return correct current user ID', () {
        // Arrange
        when(mockSupabaseService.currentUser).thenReturn(mockSupabaseUser);
        when(mockSupabaseUser.id).thenReturn('test-id');

        // Act
        final result = userService.currentUserId;

        // Assert
        expect(result, 'test-id');
      });

      test('should return correct current user email', () {
        // Arrange
        when(mockSupabaseService.currentUser).thenReturn(mockSupabaseUser);
        when(mockSupabaseUser.email).thenReturn('test@example.com');

        // Act
        final result = userService.currentUserEmail;

        // Assert
        expect(result, 'test@example.com');
      });

      test('should return null when no current user', () {
        // Arrange
        when(mockSupabaseService.currentUser).thenReturn(null);

        // Act
        final userId = userService.currentUserId;
        final userEmail = userService.currentUserEmail;

        // Assert
        expect(userId, isNull);
        expect(userEmail, isNull);
      });
    });
  });
}

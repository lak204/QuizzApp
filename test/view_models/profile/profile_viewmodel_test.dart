import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:simple_quiz_app/view_models/profile/profile_viewmodel.dart';
import 'package:simple_quiz_app/data/services/user_service.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';
import 'package:simple_quiz_app/models/user.dart';

import 'profile_viewmodel_test.mocks.dart';

@GenerateMocks([UserService, AuthService])
void main() {
  group('ProfileViewModel Tests', () {
    late ProfileViewModel profileViewModel;
    late MockUserService mockUserService;
    late MockAuthService mockAuthService;

    setUp(() {
      mockUserService = MockUserService();
      mockAuthService = MockAuthService();
      profileViewModel = ProfileViewModel(
        userService: mockUserService,
        authService: mockAuthService,
      );
    });

    group('Initial State', () {
      test('should have correct initial state', () {
        // Assert
        expect(profileViewModel.user, isNull);
        expect(profileViewModel.statistics, isNull);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, isNull);
        expect(profileViewModel.hasUser, false);
        expect(profileViewModel.hasStatistics, false);
      });
    });

    group('loadUserProfile', () {
      test('should load user profile successfully', () async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        when(mockUserService.getCurrentUserProfile())
            .thenAnswer((_) async => mockUser);

        // Act
        await profileViewModel.loadUserProfile();

        // Assert
        expect(profileViewModel.user, mockUser);
        expect(profileViewModel.hasUser, true);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, isNull);
      });

      test('should handle error when loading user profile fails', () async {
        // Arrange
        when(mockUserService.getCurrentUserProfile())
            .thenAnswer((_) async => null);

        // Act
        await profileViewModel.loadUserProfile();

        // Assert
        expect(profileViewModel.user, isNull);
        expect(profileViewModel.hasUser, false);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, 'Unable to load user profile');
      });

      test('should handle exception when loading user profile', () async {
        // Arrange
        when(mockUserService.getCurrentUserProfile())
            .thenThrow(Exception('Test error'));

        // Act
        await profileViewModel.loadUserProfile();

        // Assert
        expect(profileViewModel.user, isNull);
        expect(profileViewModel.hasUser, false);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, 'Failed to load user profile');
      });
    });

    group('loadUserStatistics', () {
      test('should load user statistics successfully', () async {
        // Arrange
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 5,
          totalQuizzesTaken: 10,
          averageScore: 85.5,
          totalQuestionsAnswered: 100,
          correctAnswers: 85,
        );
        when(mockUserService.getUserStatistics())
            .thenAnswer((_) async => mockStatistics);

        // Act
        await profileViewModel.loadUserStatistics();

        // Assert
        expect(profileViewModel.statistics, mockStatistics);
        expect(profileViewModel.hasStatistics, true);
      });

      test('should handle exception when loading user statistics', () async {
        // Arrange
        when(mockUserService.getUserStatistics())
            .thenThrow(Exception('Test error'));

        // Act
        await profileViewModel.loadUserStatistics();

        // Assert
        expect(profileViewModel.statistics, isNull);
        expect(profileViewModel.hasStatistics, false);
        // Should not set error message for statistics as it's not critical
        expect(profileViewModel.errorMessage, isNull);
      });
    });

    group('initializeProfile', () {
      test('should initialize profile data successfully', () async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 5,
          totalQuizzesTaken: 10,
          averageScore: 85.5,
          totalQuestionsAnswered: 100,
          correctAnswers: 85,
        );
        when(mockUserService.getCurrentUserProfile())
            .thenAnswer((_) async => mockUser);
        when(mockUserService.getUserStatistics())
            .thenAnswer((_) async => mockStatistics);

        // Act
        await profileViewModel.initializeProfile();

        // Assert
        expect(profileViewModel.user, mockUser);
        expect(profileViewModel.statistics, mockStatistics);
        expect(profileViewModel.hasUser, true);
        expect(profileViewModel.hasStatistics, true);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, isNull);
      });
    });

    group('updateProfile', () {
      test('should update profile successfully', () async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        when(mockUserService.updateUserProfile(
          displayName: 'Updated Name',
          avatarUrl: 'https://example.com/new-avatar.jpg',
        )).thenAnswer((_) async => true);
        when(mockUserService.getCurrentUserProfile())
            .thenAnswer((_) async => mockUser);

        // Act
        final result = await profileViewModel.updateProfile(
          displayName: 'Updated Name',
          avatarUrl: 'https://example.com/new-avatar.jpg',
        );

        // Assert
        expect(result, true);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, isNull);
        verify(mockUserService.updateUserProfile(
          displayName: 'Updated Name',
          avatarUrl: 'https://example.com/new-avatar.jpg',
        )).called(1);
        verify(mockUserService.getCurrentUserProfile()).called(1);
      });

      test('should handle profile update failure', () async {
        // Arrange
        when(mockUserService.updateUserProfile(
          displayName: 'Updated Name',
        )).thenAnswer((_) async => false);

        // Act
        final result = await profileViewModel.updateProfile(
          displayName: 'Updated Name',
        );

        // Assert
        expect(result, false);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, 'Failed to update profile');
      });

      test('should handle exception during profile update', () async {
        // Arrange
        when(mockUserService.updateUserProfile(
          displayName: 'Updated Name',
        )).thenThrow(Exception('Test error'));

        // Act
        final result = await profileViewModel.updateProfile(
          displayName: 'Updated Name',
        );

        // Assert
        expect(result, false);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, 'An error occurred while updating profile');
      });
    });

    group('signOut', () {
      test('should sign out successfully', () async {
        // Arrange
        final mockAuthResult = const AuthResult(success: true);
        when(mockAuthService.signOut())
            .thenAnswer((_) async => mockAuthResult);

        // Act
        final result = await profileViewModel.signOut();

        // Assert
        expect(result, true);
        expect(profileViewModel.user, isNull);
        expect(profileViewModel.statistics, isNull);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, isNull);
      });

      test('should handle sign out failure', () async {
        // Arrange
        const mockAuthResult = AuthResult(
          success: false,
          errorMessage: 'Sign out failed',
        );
        when(mockAuthService.signOut())
            .thenAnswer((_) async => mockAuthResult);

        // Act
        final result = await profileViewModel.signOut();

        // Assert
        expect(result, false);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, 'Sign out failed');
      });

      test('should handle exception during sign out', () async {
        // Arrange
        when(mockAuthService.signOut())
            .thenThrow(Exception('Test error'));

        // Act
        final result = await profileViewModel.signOut();

        // Assert
        expect(result, false);
        expect(profileViewModel.isLoading, false);
        expect(profileViewModel.errorMessage, 'An error occurred while signing out');
      });
    });

    group('refreshProfile', () {
      test('should refresh profile data successfully', () async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 5,
          totalQuizzesTaken: 10,
          averageScore: 85.5,
          totalQuestionsAnswered: 100,
          correctAnswers: 85,
        );
        when(mockUserService.getCurrentUserProfile())
            .thenAnswer((_) async => mockUser);
        when(mockUserService.getUserStatistics())
            .thenAnswer((_) async => mockStatistics);

        // Act
        await profileViewModel.refreshProfile();

        // Assert
        expect(profileViewModel.user, mockUser);
        expect(profileViewModel.statistics, mockStatistics);
        expect(profileViewModel.hasUser, true);
        expect(profileViewModel.hasStatistics, true);
      });
    });

    group('clearError', () {
      test('should clear error message', () async {
        // Arrange
        when(mockUserService.getCurrentUserProfile())
            .thenAnswer((_) async => null);
        await profileViewModel.loadUserProfile(); // This sets an error
        expect(profileViewModel.errorMessage, isNotNull);

        // Act
        profileViewModel.clearError();

        // Assert
        expect(profileViewModel.errorMessage, isNull);
      });
    });
  });
}

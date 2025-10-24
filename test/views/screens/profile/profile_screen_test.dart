import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:simple_quiz_app/views/screens/profile/profile_screen.dart';
import 'package:simple_quiz_app/view_models/profile/profile_viewmodel.dart';
import 'package:simple_quiz_app/models/user.dart';

import 'profile_screen_test.mocks.dart';

@GenerateMocks([ProfileViewModel])
void main() {
  group('ProfileScreen Widget Tests', () {
    late MockProfileViewModel mockProfileViewModel;

    setUp(() {
      mockProfileViewModel = MockProfileViewModel();
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: ChangeNotifierProvider<ProfileViewModel>(
          create: (_) => mockProfileViewModel,
          child: const ProfileScreen(),
        ),
      );
    }

    group('Loading State', () {
      testWidgets('should show loading indicator when loading and no user', (WidgetTester tester) async {
        // Arrange
        when(mockProfileViewModel.isLoading).thenReturn(true);
        when(mockProfileViewModel.hasUser).thenReturn(false);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Assert
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Profile'), findsOneWidget);
      });
    });

    group('Error State', () {
      testWidgets('should show error message when error occurs and no user', (WidgetTester tester) async {
        // Arrange
        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(false);
        when(mockProfileViewModel.errorMessage).thenReturn('Test error message');

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Assert
        expect(find.text('Error Loading Profile'), findsOneWidget);
        expect(find.text('Test error message'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });

      testWidgets('should call initializeProfile when retry button is tapped', (WidgetTester tester) async {
        // Arrange
        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(false);
        when(mockProfileViewModel.errorMessage).thenReturn('Test error message');

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();
        await tester.tap(find.text('Retry'));
        await tester.pump();

        // Assert
        verify(mockProfileViewModel.clearError()).called(1);
        verify(mockProfileViewModel.initializeProfile()).called(1);
      });
    });

    group('No User State', () {
      testWidgets('should show no user message when no user found', (WidgetTester tester) async {
        // Arrange
        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(false);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Assert
        expect(find.text('No user profile found'), findsOneWidget);
      });
    });

    group('User Profile Display', () {
      testWidgets('should display user profile information correctly', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          avatarUrl: 'https://example.com/avatar.jpg',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 5,
          totalQuizzesTaken: 10,
          averageScore: 85.5,
          totalQuestionsAnswered: 100,
          correctAnswers: 85,
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(true);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(mockStatistics);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Assert
        expect(find.text('Test User'), findsOneWidget);
        expect(find.text('test@example.com'), findsOneWidget);
        expect(find.text('Member since'), findsOneWidget);
        expect(find.text('Statistics'), findsOneWidget);
        expect(find.text('Quizzes Created'), findsOneWidget);
        expect(find.text('5'), findsOneWidget);
        expect(find.text('Quizzes Taken'), findsOneWidget);
        expect(find.text('10'), findsOneWidget);
        expect(find.text('Average Score'), findsOneWidget);
        expect(find.text('85.5%'), findsOneWidget);
        expect(find.text('Accuracy'), findsOneWidget);
        expect(find.text('85.0%'), findsOneWidget);
      });

      testWidgets('should display user with email fallback when no display name', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 0,
          totalQuizzesTaken: 0,
          averageScore: 0.0,
          totalQuestionsAnswered: 0,
          correctAnswers: 0,
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(true);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(mockStatistics);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Assert
        expect(find.text('test@example.com'), findsNWidgets(2)); // Once in title, once in subtitle
        expect(find.text('Member since'), findsOneWidget);
      });

      testWidgets('should display user initials when no avatar', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'John Doe',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 0,
          totalQuizzesTaken: 0,
          averageScore: 0.0,
          totalQuestionsAnswered: 0,
          correctAnswers: 0,
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(true);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(mockStatistics);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Assert
        expect(find.text('JD'), findsOneWidget); // User initials
        expect(find.byType(CircleAvatar), findsOneWidget);
      });

      testWidgets('should show loading indicator for statistics when not loaded', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(false);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(null);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Assert
        expect(find.text('Statistics'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });
    });

    group('Action Buttons', () {
      testWidgets('should display all action buttons', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 0,
          totalQuizzesTaken: 0,
          averageScore: 0.0,
          totalQuestionsAnswered: 0,
          correctAnswers: 0,
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(true);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(mockStatistics);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Assert
        expect(find.text('Account Actions'), findsOneWidget);
        expect(find.text('Edit Profile'), findsOneWidget);
        expect(find.text('Change Password'), findsOneWidget);
        expect(find.text('Sign Out'), findsOneWidget);
        expect(find.byIcon(Icons.edit), findsOneWidget);
        expect(find.byIcon(Icons.lock), findsOneWidget);
        expect(find.byIcon(Icons.logout), findsOneWidget);
      });

      testWidgets('should show coming soon dialog for edit profile', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 0,
          totalQuizzesTaken: 0,
          averageScore: 0.0,
          totalQuestionsAnswered: 0,
          correctAnswers: 0,
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(true);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(mockStatistics);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();
        await tester.tap(find.text('Edit Profile'));
        await tester.pump();

        // Assert
        expect(find.text('Edit Profile Coming Soon'), findsOneWidget);
        expect(find.text('The Edit Profile feature is currently under development.'), findsOneWidget);
        expect(find.text('OK'), findsOneWidget);
      });

      testWidgets('should show coming soon dialog for change password', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 0,
          totalQuizzesTaken: 0,
          averageScore: 0.0,
          totalQuestionsAnswered: 0,
          correctAnswers: 0,
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(true);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(mockStatistics);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();
        await tester.tap(find.text('Change Password'));
        await tester.pump();

        // Assert
        expect(find.text('Change Password Coming Soon'), findsOneWidget);
        expect(find.text('The Change Password feature is currently under development.'), findsOneWidget);
        expect(find.text('OK'), findsOneWidget);
      });
    });

    group('App Bar', () {
      testWidgets('should display app bar with correct title and refresh button', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 0,
          totalQuizzesTaken: 0,
          averageScore: 0.0,
          totalQuestionsAnswered: 0,
          correctAnswers: 0,
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(true);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(mockStatistics);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Assert
        expect(find.text('Profile'), findsOneWidget);
        expect(find.byIcon(Icons.refresh), findsOneWidget);
      });

      testWidgets('should call refreshProfile when refresh button is tapped', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 0,
          totalQuizzesTaken: 0,
          averageScore: 0.0,
          totalQuestionsAnswered: 0,
          correctAnswers: 0,
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(true);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(mockStatistics);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();
        await tester.tap(find.byIcon(Icons.refresh));
        await tester.pump();

        // Assert
        verify(mockProfileViewModel.refreshProfile()).called(1);
      });
    });

    group('Pull to Refresh', () {
      testWidgets('should call refreshProfile when pull to refresh is triggered', (WidgetTester tester) async {
        // Arrange
        final mockUser = User(
          id: 'test-id',
          email: 'test@example.com',
          displayName: 'Test User',
          createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        );
        final mockStatistics = const UserStatistics(
          totalQuizzesCreated: 0,
          totalQuizzesTaken: 0,
          averageScore: 0.0,
          totalQuestionsAnswered: 0,
          correctAnswers: 0,
        );

        when(mockProfileViewModel.isLoading).thenReturn(false);
        when(mockProfileViewModel.hasUser).thenReturn(true);
        when(mockProfileViewModel.hasStatistics).thenReturn(true);
        when(mockProfileViewModel.user).thenReturn(mockUser);
        when(mockProfileViewModel.statistics).thenReturn(mockStatistics);
        when(mockProfileViewModel.errorMessage).thenReturn(null);

        // Act
        await tester.pumpWidget(createTestWidget());
        await tester.pump();
        await tester.fling(find.byType(RefreshIndicator), const Offset(0, 500), 1000);
        await tester.pump();

        // Assert
        verify(mockProfileViewModel.refreshProfile()).called(1);
      });
    });
  });
}

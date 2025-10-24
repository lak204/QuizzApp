import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/views/widgets/quiz_list_item.dart';
import 'package:simple_quiz_app/models/quiz.dart';

void main() {
  group('QuizListItem Widget Tests', () {
    late Quiz mockQuiz;

    setUp(() {
      mockQuiz = Quiz(
        id: 1,
        title: 'Test Quiz Title',
        importedAt: DateTime.now(),
        questionCount: 5,
      );
    });

    Widget createTestWidget({
      Quiz? quiz,
      VoidCallback? onTap,
      VoidCallback? onDelete,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: QuizListItem(
            quiz: quiz ?? mockQuiz,
            onTap: onTap,
            onDelete: onDelete,
          ),
        ),
      );
    }

    testWidgets('should display quiz information correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Test Quiz Title'), findsOneWidget);
      expect(find.text('5 questions'), findsOneWidget);
      expect(find.byIcon(Icons.quiz), findsOneWidget);
      expect(find.byIcon(Icons.help_outline), findsOneWidget);
      expect(find.byIcon(Icons.access_time), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_ios), findsOneWidget);
    });

    testWidgets('should handle singular question count', (WidgetTester tester) async {
      // Arrange
      final singleQuestionQuiz = Quiz(
        id: 1,
        title: 'Single Question Quiz',
        importedAt: DateTime.now(),
        questionCount: 1,
      );

      // Act
      await tester.pumpWidget(createTestWidget(quiz: singleQuestionQuiz));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('1 question'), findsOneWidget);
    });

    testWidgets('should handle plural question count', (WidgetTester tester) async {
      // Arrange
      final multipleQuestionsQuiz = Quiz(
        id: 1,
        title: 'Multiple Questions Quiz',
        importedAt: DateTime.now(),
        questionCount: 10,
      );

      // Act
      await tester.pumpWidget(createTestWidget(quiz: multipleQuestionsQuiz));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('10 questions'), findsOneWidget);
    });

    testWidgets('should handle long quiz titles with ellipsis', (WidgetTester tester) async {
      // Arrange
      final longTitleQuiz = Quiz(
        id: 1,
        title: 'This is a very long quiz title that should be truncated with ellipsis when it exceeds the available space',
        importedAt: DateTime.now(),
        questionCount: 5,
      );

      // Act
      await tester.pumpWidget(createTestWidget(quiz: longTitleQuiz));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text(longTitleQuiz.title), findsOneWidget);
      // The text should be displayed but may be truncated in the UI
    });

    testWidgets('should call onTap when tapped', (WidgetTester tester) async {
      // Arrange
      bool onTapCalled = false;
      void onTap() {
        onTapCalled = true;
      }

      // Act
      await tester.pumpWidget(createTestWidget(onTap: onTap));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(QuizListItem));
      await tester.pumpAndSettle();

      // Assert
      expect(onTapCalled, true);
    });

    testWidgets('should call onDelete when delete button is tapped', (WidgetTester tester) async {
      // Arrange
      bool onDeleteCalled = false;
      void onDelete() {
        onDeleteCalled = true;
      }

      // Act
      await tester.pumpWidget(createTestWidget(onDelete: onDelete));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Assert
      expect(onDeleteCalled, true);
    });

    testWidgets('should not show delete button when onDelete is null', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('should format date correctly for today', (WidgetTester tester) async {
      // Arrange
      final todayQuiz = Quiz(
        id: 1,
        title: 'Today Quiz',
        importedAt: DateTime.now(),
        questionCount: 5,
      );

      // Act
      await tester.pumpWidget(createTestWidget(quiz: todayQuiz));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('should format date correctly for yesterday', (WidgetTester tester) async {
      // Arrange
      final yesterdayQuiz = Quiz(
        id: 1,
        title: 'Yesterday Quiz',
        importedAt: DateTime.now().subtract(const Duration(days: 1)),
        questionCount: 5,
      );

      // Act
      await tester.pumpWidget(createTestWidget(quiz: yesterdayQuiz));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Yesterday'), findsOneWidget);
    });

    testWidgets('should format date correctly for days ago', (WidgetTester tester) async {
      // Arrange
      final daysAgoQuiz = Quiz(
        id: 1,
        title: 'Days Ago Quiz',
        importedAt: DateTime.now().subtract(const Duration(days: 3)),
        questionCount: 5,
      );

      // Act
      await tester.pumpWidget(createTestWidget(quiz: daysAgoQuiz));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('3 days ago'), findsOneWidget);
    });

    testWidgets('should format date correctly for weeks ago', (WidgetTester tester) async {
      // Arrange
      final weeksAgoQuiz = Quiz(
        id: 1,
        title: 'Weeks Ago Quiz',
        importedAt: DateTime.now().subtract(const Duration(days: 14)),
        questionCount: 5,
      );

      // Act
      await tester.pumpWidget(createTestWidget(quiz: weeksAgoQuiz));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('2 weeks ago'), findsOneWidget);
    });

    testWidgets('should format date correctly for months ago', (WidgetTester tester) async {
      // Arrange
      final monthsAgoQuiz = Quiz(
        id: 1,
        title: 'Months Ago Quiz',
        importedAt: DateTime(2023, 1, 15),
        questionCount: 5,
      );

      // Act
      await tester.pumpWidget(createTestWidget(quiz: monthsAgoQuiz));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('15/1/2023'), findsOneWidget);
    });

    testWidgets('should have correct card structure', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(Card), findsOneWidget);
      expect(find.byType(ListTile), findsOneWidget);
      expect(find.byType(CircleAvatar), findsOneWidget);
    });

    testWidgets('should have correct delete button styling', (WidgetTester tester) async {
      // Arrange
      void onDelete() {}

      // Act
      await tester.pumpWidget(createTestWidget(onDelete: onDelete));
      await tester.pumpAndSettle();

      // Assert
      final deleteButton = find.byIcon(Icons.delete_outline);
      expect(deleteButton, findsOneWidget);
    });
  });

  group('EmptyQuizListWidget Widget Tests', () {
    Widget createTestWidget({VoidCallback? onImportTap}) {
      return MaterialApp(
        home: Scaffold(
          body: EmptyQuizListWidget(onImportTap: onImportTap),
        ),
      );
    }

    testWidgets('should display empty state correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('No Quizzes Yet'), findsOneWidget);
      expect(find.text('Import an Excel file to create your first quiz and start practicing!'), findsOneWidget);
      expect(find.byIcon(Icons.quiz_outlined), findsOneWidget);
    });

    testWidgets('should show import button when onImportTap is provided', (WidgetTester tester) async {
      // Arrange
      void onImportTap() {}

      // Act
      await tester.pumpWidget(createTestWidget(onImportTap: onImportTap));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Import Excel File'), findsOneWidget);
      expect(find.byIcon(Icons.upload_file), findsOneWidget);
    });

    testWidgets('should not show import button when onImportTap is null', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Import Excel File'), findsNothing);
      expect(find.byIcon(Icons.upload_file), findsNothing);
    });

    testWidgets('should call onImportTap when import button is tapped', (WidgetTester tester) async {
      // Arrange
      bool onImportTapCalled = false;
      void onImportTap() {
        onImportTapCalled = true;
      }

      // Act
      await tester.pumpWidget(createTestWidget(onImportTap: onImportTap));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Import Excel File'));
      await tester.pumpAndSettle();

      // Assert
      expect(onImportTapCalled, true);
    });

    testWidgets('should have correct styling', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(Padding), findsOneWidget);
      expect(find.byType(Column), findsOneWidget);
    });
  });
}

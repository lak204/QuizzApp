import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/views/screens/quiz_list_screen.dart';
import 'package:simple_quiz_app/view_models/quiz_list_viewmodel.dart';
import 'package:simple_quiz_app/models/quiz.dart';

// Mock QuizListViewModel for testing
class MockQuizListViewModel extends QuizListViewModel {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  List<Quiz> _quizzes = [];

  @override
  List<Quiz> get quizzes => _quizzes;

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  @override
  String? get successMessage => _successMessage;

  @override
  bool get hasQuizzes => _quizzes.isNotEmpty;

  @override
  int get quizCount => _quizzes.length;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void setSuccess(String? success) {
    _successMessage = success;
    notifyListeners();
  }

  void setQuizzes(List<Quiz> quizzes) {
    _quizzes = quizzes;
    notifyListeners();
  }

  @override
  Future<void> fetchQuizzes() async {
    // Mock implementation
  }

  @override
  Future<void> refreshQuizzes() async {
    // Mock implementation
  }

  @override
  Future<void> deleteQuiz(int quizId) async {
    // Mock implementation
  }

  @override
  void reset() {
    _quizzes.clear();
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}

void main() {
  group('QuizListScreen Widget Tests', () {
    late MockQuizListViewModel mockViewModel;

    setUp(() {
      mockViewModel = MockQuizListViewModel();
    });

    tearDown(() {
      // Don't dispose the mock view model as it's managed by the test framework
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: ChangeNotifierProvider<QuizListViewModel>(
          create: (_) => mockViewModel,
          child: const QuizListScreen(),
        ),
      );
    }

    testWidgets('should display loading indicator when loading', (WidgetTester tester) async {
      // Arrange
      mockViewModel.setLoading(true);

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading quizzes...'), findsOneWidget);
    });

    testWidgets('should display error message when error occurs', (WidgetTester tester) async {
      // Arrange
      mockViewModel.setError('Failed to load quizzes');

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Error Loading Quizzes'), findsOneWidget);
      expect(find.text('Failed to load quizzes'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('should display empty state when no quizzes', (WidgetTester tester) async {
      // Arrange
      mockViewModel.setQuizzes([]);

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('No Quizzes Yet'), findsOneWidget);
      expect(find.text('Import an Excel file to create your first quiz and start practicing!'), findsOneWidget);
      expect(find.text('Import Excel File'), findsOneWidget);
      expect(find.byIcon(Icons.quiz_outlined), findsOneWidget);
    });

    testWidgets('should display quiz list when quizzes are available', (WidgetTester tester) async {
      // Arrange
      final mockQuizzes = [
        Quiz(
          id: 1,
          title: 'Test Quiz 1',
          importedAt: DateTime.now(),
          questionCount: 5,
        ),
        Quiz(
          id: 2,
          title: 'Test Quiz 2',
          importedAt: DateTime.now(),
          questionCount: 10,
        ),
      ];
      mockViewModel.setQuizzes(mockQuizzes);

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Test Quiz 1'), findsOneWidget);
      expect(find.text('Test Quiz 2'), findsOneWidget);
      expect(find.text('5 questions'), findsOneWidget);
      expect(find.text('10 questions'), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should display success message banner', (WidgetTester tester) async {
      // Arrange
      final mockQuizzes = [
        Quiz(
          id: 1,
          title: 'Test Quiz',
          importedAt: DateTime.now(),
          questionCount: 5,
        ),
      ];
      mockViewModel.setQuizzes(mockQuizzes);
      mockViewModel.setSuccess('Quiz imported successfully');

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Quiz imported successfully'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('should have refresh button in app bar', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.refresh), findsOneWidget);
      expect(find.text('My Quizzes'), findsOneWidget);
    });

    testWidgets('should have bottom navigation bar', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('Quizzes'), findsOneWidget);
      expect(find.text('Import'), findsOneWidget);
    });

    testWidgets('should handle quiz item tap', (WidgetTester tester) async {
      // Arrange
      final mockQuizzes = [
        Quiz(
          id: 1,
          title: 'Test Quiz',
          importedAt: DateTime.now(),
          questionCount: 5,
        ),
      ];
      mockViewModel.setQuizzes(mockQuizzes);

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Test Quiz'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Starting quiz: Test Quiz'), findsOneWidget);
    });

    testWidgets('should handle quiz deletion dialog', (WidgetTester tester) async {
      // Arrange
      final mockQuizzes = [
        Quiz(
          id: 1,
          title: 'Test Quiz',
          importedAt: DateTime.now(),
          questionCount: 5,
        ),
      ];
      mockViewModel.setQuizzes(mockQuizzes);

      // Act
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Delete Quiz'), findsOneWidget);
      expect(find.text('Are you sure you want to delete "Test Quiz"? This action cannot be undone.'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });
  });
}
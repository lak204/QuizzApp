import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/view_models/quiz/create_quiz_viewmodel.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';

// Mock repository for testing
class MockQuizRepository implements QuizRepository {
  bool shouldThrowError = false;
  List<Quiz> savedQuizzes = [];
  List<List<Question>> savedQuestions = [];

  @override
  Future<Quiz> saveQuiz(Quiz quiz, List<Question> questions) async {
    if (shouldThrowError) {
      throw Exception('Database error');
    }
    savedQuizzes.add(quiz);
    savedQuestions.add(questions);
    return quiz.copyWith(id: savedQuizzes.length);
  }

  @override
  Future<List<Quiz>> getAllQuizzes() async {
    return savedQuizzes;
  }

  @override
  Future<Quiz?> getQuizById(int id) async {
    return savedQuizzes.firstWhere((q) => q.id == id);
  }

  @override
  Future<List<Question>> getQuestionsByQuizId(int quizId) async {
    return savedQuestions[quizId - 1];
  }

  @override
  Future<void> deleteQuiz(int quizId) async {
    savedQuizzes.removeWhere((q) => q.id == quizId);
  }

  @override
  Future<void> updateQuiz(Quiz quiz) async {
    final index = savedQuizzes.indexWhere((q) => q.id == quiz.id);
    if (index != -1) {
      savedQuizzes[index] = quiz;
    }
  }

  @override
  Future<void> updateQuizWithQuestions(Quiz quiz, List<Question> questions) async {
    await updateQuiz(quiz);
    final idx = (quiz.id ?? 1) - 1;
    if (idx >= 0 && idx < savedQuestions.length) {
      savedQuestions[idx] = questions;
    }
  }

  @override
  Future<int> getQuizCount() async {
    return savedQuizzes.length;
  }

  @override
  Future<int> getTotalQuestionCount() async {
    return savedQuestions.fold<int>(0, (sum, questions) => sum + questions.length);
  }

  @override
  Future<List<Quiz>> getUserQuizzes(String userId) async => savedQuizzes.where((quiz) => quiz.creatorId == userId).toList();

  @override
  Future<List<Quiz>> getPublicQuizzes() async => savedQuizzes.where((quiz) => quiz.isPublic).toList();

  @override
  Future<QuizSession> saveQuizSession(QuizSession session) async => session;

  @override
  Future<List<QuizSession>> getRecentQuizSessions(String userId, {int limit = 10}) async => [];

  @override
  Future<List<Map<String, dynamic>>> getRecentQuizSessionsWithDetails(String userId, {int limit = 10}) async => [];
  
  @override
  Future<void> updateQuizSessionProgress(int sessionId, int currentQuestionIndex, Map<int, String> userAnswers) async {}
  
  @override
  Future<QuizSession?> getQuizSessionById(int sessionId) async => null;
  
  @override
  Future<QuizSession?> getActiveQuizSession(int quizId, String userId) async => null;
  
  @override
  Future<List<QuizSession>> getActiveSessions(String userId) async => [];
  
  @override
  Future<void> deleteQuizSession(int sessionId) async {}

  @override
  Future<List<Quiz>> searchQuizzes(String keyword) async {
    final lower = keyword.toLowerCase();
    return savedQuizzes.where((q) => q.title.toLowerCase().contains(lower)).toList();
  }
}

void main() {
  group('CreateQuizViewModel', () {
    late CreateQuizViewModel viewModel;
    late MockQuizRepository mockRepository;

    setUp(() {
      mockRepository = MockQuizRepository();
      viewModel = CreateQuizViewModel(quizRepository: mockRepository);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('should initialize with one empty question', () {
      expect(viewModel.questions.length, 1);
      expect(viewModel.questionCount, 1);
      expect(viewModel.hasQuestions, true);
    });

    test('should add questions correctly', () {
      viewModel.addQuestion();
      expect(viewModel.questions.length, 2);
      expect(viewModel.questionCount, 2);
    });

    test('should remove questions correctly', () {
      viewModel.addQuestion(); // Now we have 2 questions
      viewModel.removeQuestion(0);
      expect(viewModel.questions.length, 1);
      expect(viewModel.questionCount, 1);
    });

    test('should not remove the last question', () {
      expect(viewModel.questions.length, 1);
      viewModel.removeQuestion(0);
      expect(viewModel.questions.length, 1); // Should still have 1 question
    });

    test('should update question text correctly', () {
      viewModel.updateQuestionText(0, 'What is 2+2?');
      expect(viewModel.questions[0].questionText, 'What is 2+2?');
    });

    test('should update answer options correctly', () {
      viewModel.updateAnswerOption(0, 'A', '2');
      viewModel.updateAnswerOption(0, 'B', '3');
      viewModel.updateAnswerOption(0, 'C', '4');
      viewModel.updateAnswerOption(0, 'D', '5');
      
      expect(viewModel.questions[0].optionA, '2');
      expect(viewModel.questions[0].optionB, '3');
      expect(viewModel.questions[0].optionC, '4');
      expect(viewModel.questions[0].optionD, '5');
    });

    test('should set correct answer correctly', () {
      viewModel.setCorrectAnswer(0, 'C');
      expect(viewModel.questions[0].correctAnswer, 'C');
    });

    test('should set category correctly', () {
      viewModel.setCategory('Math');
      expect(viewModel.selectedCategory, 'Math');
    });

    test('should set difficulty correctly', () {
      viewModel.setDifficulty('Easy');
      expect(viewModel.selectedDifficulty, 'Easy');
    });

    test('should validate form correctly - valid data', () async {
      // Set up valid form data
      viewModel.titleController.text = 'Test Quiz';
      viewModel.setCategory('Math');
      viewModel.setDifficulty('Easy');
      viewModel.updateQuestionText(0, 'What is 2+2?');
      viewModel.updateAnswerOption(0, 'A', '2');
      viewModel.updateAnswerOption(0, 'B', '3');
      viewModel.updateAnswerOption(0, 'C', '4');
      viewModel.updateAnswerOption(0, 'D', '5');
      viewModel.setCorrectAnswer(0, 'C');

      final result = await viewModel.createQuiz();
      
      expect(result, true);
      expect(mockRepository.savedQuizzes.length, 1);
      expect(mockRepository.savedQuestions.length, 1);
      expect(mockRepository.savedQuizzes[0].title, 'Test Quiz');
      expect(mockRepository.savedQuizzes[0].category, 'Math');
      expect(mockRepository.savedQuizzes[0].difficulty, 'Easy');
    });

    test('should validate form correctly - missing title', () async {
      // Set up invalid form data (missing title)
      viewModel.setCategory('Math');
      viewModel.setDifficulty('Easy');
      viewModel.updateQuestionText(0, 'What is 2+2?');
      viewModel.updateAnswerOption(0, 'A', '2');
      viewModel.updateAnswerOption(0, 'B', '3');
      viewModel.updateAnswerOption(0, 'C', '4');
      viewModel.updateAnswerOption(0, 'D', '5');
      viewModel.setCorrectAnswer(0, 'C');

      final result = await viewModel.createQuiz();
      
      expect(result, false);
      expect(viewModel.validationErrors.containsKey('title'), true);
      expect(mockRepository.savedQuizzes.length, 0);
    });

    test('should validate form correctly - missing category', () async {
      // Set up invalid form data (missing category)
      viewModel.titleController.text = 'Test Quiz';
      viewModel.setDifficulty('Easy');
      viewModel.updateQuestionText(0, 'What is 2+2?');
      viewModel.updateAnswerOption(0, 'A', '2');
      viewModel.updateAnswerOption(0, 'B', '3');
      viewModel.updateAnswerOption(0, 'C', '4');
      viewModel.updateAnswerOption(0, 'D', '5');
      viewModel.setCorrectAnswer(0, 'C');

      final result = await viewModel.createQuiz();
      
      expect(result, false);
      expect(viewModel.validationErrors.containsKey('category'), true);
      expect(mockRepository.savedQuizzes.length, 0);
    });

    test('should validate form correctly - missing difficulty', () async {
      // Set up invalid form data (missing difficulty)
      viewModel.titleController.text = 'Test Quiz';
      viewModel.setCategory('Math');
      viewModel.updateQuestionText(0, 'What is 2+2?');
      viewModel.updateAnswerOption(0, 'A', '2');
      viewModel.updateAnswerOption(0, 'B', '3');
      viewModel.updateAnswerOption(0, 'C', '4');
      viewModel.updateAnswerOption(0, 'D', '5');
      viewModel.setCorrectAnswer(0, 'C');

      final result = await viewModel.createQuiz();
      
      expect(result, false);
      expect(viewModel.validationErrors.containsKey('difficulty'), true);
      expect(mockRepository.savedQuizzes.length, 0);
    });

    test('should validate form correctly - missing question text', () async {
      // Set up invalid form data (missing question text)
      viewModel.titleController.text = 'Test Quiz';
      viewModel.setCategory('Math');
      viewModel.setDifficulty('Easy');
      viewModel.updateAnswerOption(0, 'A', '2');
      viewModel.updateAnswerOption(0, 'B', '3');
      viewModel.updateAnswerOption(0, 'C', '4');
      viewModel.updateAnswerOption(0, 'D', '5');
      viewModel.setCorrectAnswer(0, 'C');

      final result = await viewModel.createQuiz();
      
      expect(result, false);
      expect(viewModel.validationErrors.containsKey('question_0'), true);
      expect(mockRepository.savedQuizzes.length, 0);
    });

    test('should validate form correctly - missing answer options', () async {
      // Set up invalid form data (missing answer options)
      viewModel.titleController.text = 'Test Quiz';
      viewModel.setCategory('Math');
      viewModel.setDifficulty('Easy');
      viewModel.updateQuestionText(0, 'What is 2+2?');
      viewModel.setCorrectAnswer(0, 'C');

      final result = await viewModel.createQuiz();
      
      expect(result, false);
      expect(viewModel.validationErrors.containsKey('question_0'), true);
      expect(mockRepository.savedQuizzes.length, 0);
    });

    test('should validate form correctly - missing correct answer', () async {
      // Set up invalid form data (missing correct answer)
      viewModel.titleController.text = 'Test Quiz';
      viewModel.setCategory('Math');
      viewModel.setDifficulty('Easy');
      viewModel.updateQuestionText(0, 'What is 2+2?');
      viewModel.updateAnswerOption(0, 'A', '2');
      viewModel.updateAnswerOption(0, 'B', '3');
      viewModel.updateAnswerOption(0, 'C', '4');
      viewModel.updateAnswerOption(0, 'D', '5');

      final result = await viewModel.createQuiz();
      
      expect(result, false);
      expect(viewModel.validationErrors.containsKey('question_0'), true);
      expect(mockRepository.savedQuizzes.length, 0);
    });

    test('should handle repository errors correctly', () async {
      // Set up valid form data
      viewModel.titleController.text = 'Test Quiz';
      viewModel.setCategory('Math');
      viewModel.setDifficulty('Easy');
      viewModel.updateQuestionText(0, 'What is 2+2?');
      viewModel.updateAnswerOption(0, 'A', '2');
      viewModel.updateAnswerOption(0, 'B', '3');
      viewModel.updateAnswerOption(0, 'C', '4');
      viewModel.updateAnswerOption(0, 'D', '5');
      viewModel.setCorrectAnswer(0, 'C');

      // Make repository throw error
      mockRepository.shouldThrowError = true;

      final result = await viewModel.createQuiz();
      
      expect(result, false);
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.errorMessage!.contains('Failed to create quiz'), true);
    });

    test('should reset form correctly', () {
      // Set up some data
      viewModel.titleController.text = 'Test Quiz';
      viewModel.setCategory('Math');
      viewModel.setDifficulty('Easy');
      viewModel.addQuestion();

      // Reset form
      viewModel.resetForm();

      expect(viewModel.titleController.text, '');
      expect(viewModel.selectedCategory, null);
      expect(viewModel.selectedDifficulty, null);
      expect(viewModel.questions.length, 1); // Should have one empty question
      expect(viewModel.validationErrors.isEmpty, true);
    });

    test('should have correct predefined categories', () {
      expect(CreateQuizViewModel.categories, isNotEmpty);
      expect(CreateQuizViewModel.categories.contains('Math'), true);
      expect(CreateQuizViewModel.categories.contains('Science'), true);
      expect(CreateQuizViewModel.categories.contains('Custom'), true);
    });

    test('should have correct predefined difficulty levels', () {
      expect(CreateQuizViewModel.difficultyLevels, isNotEmpty);
      expect(CreateQuizViewModel.difficultyLevels.contains('Easy'), true);
      expect(CreateQuizViewModel.difficultyLevels.contains('Medium'), true);
      expect(CreateQuizViewModel.difficultyLevels.contains('Hard'), true);
    });
  });

  group('QuestionFormData', () {
    test('should initialize with empty values', () {
      final questionData = QuestionFormData();
      
      expect(questionData.questionText, '');
      expect(questionData.optionA, '');
      expect(questionData.optionB, '');
      expect(questionData.optionC, '');
      expect(questionData.optionD, '');
      expect(questionData.correctAnswer, '');
      expect(questionData.isValid, false);
    });

    test('should validate correctly when all fields are filled', () {
      final questionData = QuestionFormData(
        questionText: 'What is 2+2?',
        optionA: '2',
        optionB: '3',
        optionC: '4',
        optionD: '5',
        correctAnswer: 'C',
      );
      
      expect(questionData.isValid, true);
    });

    test('should get correct option text', () {
      final questionData = QuestionFormData(
        optionA: 'Two',
        optionB: 'Three',
        optionC: 'Four',
        optionD: 'Five',
        correctAnswer: 'C',
      );
      
      expect(questionData.correctOptionText, 'Four');
    });

    test('should get all options as list', () {
      final questionData = QuestionFormData(
        optionA: 'Two',
        optionB: 'Three',
        optionC: 'Four',
        optionD: 'Five',
      );
      
      expect(questionData.options, ['Two', 'Three', 'Four', 'Five']);
    });
  });
}

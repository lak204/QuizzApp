import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/quiz_repository.dart';
import '../models/quiz_model.dart';
import '../models/question_model.dart';
import '../data/network/app_exception.dart';

// Provider for QuizRepository
final quizRepositoryProvider = Provider((ref) => QuizRepository());

// Provider for all quizzes
final quizzesProvider = FutureProvider<List<QuizModel>>((ref) async {
  final repository = ref.read(quizRepositoryProvider);
  return repository.getAllQuizzes();
});

// Provider for quiz categories
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final repository = ref.read(quizRepositoryProvider);
  return repository.getCategories();
});

// Provider for current quiz state using Notifier
final currentQuizProvider = NotifierProvider<QuizViewModel, AsyncValue<QuizModel?>>(
  () => QuizViewModel(),
);

class QuizViewModel extends Notifier<AsyncValue<QuizModel?>> {
  late final QuizRepository _quizRepository;
  int _currentQuestionIndex = 0;

  @override
  AsyncValue<QuizModel?> build() {
    _quizRepository = ref.read(quizRepositoryProvider);
    return const AsyncValue.data(null);
  }

  int get currentQuestionIndex => _currentQuestionIndex;

  // Start a quiz
  Future<void> startQuiz(String quizId) async {
  state = const AsyncValue.loading();
    try {
      final quiz = await _quizRepository.getQuizById(quizId);
      final startedQuiz = quiz.copyWith(
        startedAt: DateTime.now(),
        isCompleted: false,
        score: 0,
      );
      _currentQuestionIndex = 0;
  state = AsyncValue.data(startedQuiz);
    } on AppException catch (e) {
  state = AsyncValue.error(e.message, StackTrace.current);
    } catch (e) {
  state = const AsyncValue.error('Failed to start quiz', StackTrace.empty);
    }
  }

  // Load a quiz by ID
  Future<void> loadQuiz(QuizModel quiz) async {
    try {
      final startedQuiz = quiz.copyWith(
        startedAt: DateTime.now(),
        isCompleted: false,
        score: 0,
      );
      _currentQuestionIndex = 0;
  state = AsyncValue.data(startedQuiz);
    } catch (e) {
  state = const AsyncValue.error('Failed to load quiz', StackTrace.empty);
    }
  }

  // Answer a question
  void answerQuestion(int questionIndex, int answerIndex) {
  state.whenData((quiz) {
      if (quiz == null) return;

      final questions = List<QuestionModel>.from(quiz.questions);
      final question = questions[questionIndex];

      // Update question with user's answer
      questions[questionIndex] = question.copyWith(
        isAnswered: true,
        userAnswerIndex: answerIndex,
      );

      // Calculate score
      int newScore = quiz.score;
      if (answerIndex == question.correctAnswerIndex) {
        newScore++;
      }

      final updatedQuiz = quiz.copyWith(
        questions: questions,
        score: newScore,
      );

  state = AsyncValue.data(updatedQuiz);
    });
  }

  // Move to next question
  void nextQuestion() {
    state.whenData((quiz) {
      if (quiz == null) return;
      if (_currentQuestionIndex < quiz.questions.length - 1) {
        _currentQuestionIndex++;
      }
    });
  }

  // Move to previous question
  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
    }
  }

  // Go to specific question
  void goToQuestion(int index) {
    state.whenData((quiz) {
      if (quiz == null) return;
      if (index >= 0 && index < quiz.questions.length) {
        _currentQuestionIndex = index;
      }
    });
  }

  // Submit quiz
  Future<QuizModel?> submitQuiz() async {
    final current = state.maybeWhen<QuizModel?>(data: (q) => q, orElse: () => null);
    if (current == null) return null;
    try {
      final submittedQuiz = current.copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
      );
      final completed = await _quizRepository.submitQuizResults(submittedQuiz);
      state = AsyncValue.data(completed);
      return completed;
    } catch (e) {
      state = const AsyncValue.error('Failed to submit quiz', StackTrace.empty);
      return null;
    }
  }

  // Reset quiz
  void resetQuiz() {
  state = const AsyncValue.data(null);
    _currentQuestionIndex = 0;
  }

  // Get current question
  QuestionModel? getCurrentQuestion() {
    return state.whenOrNull(
      data: (quiz) {
        if (quiz == null || _currentQuestionIndex >= quiz.questions.length) {
          return null;
        }
        return quiz.questions[_currentQuestionIndex];
      },
    );
  }

  // Check if all questions are answered
  bool areAllQuestionsAnswered() {
    return state.whenOrNull(
          data: (quiz) {
            if (quiz == null) return false;
            return quiz.questions.every((q) => q.isAnswered);
          },
        ) ??
        false;
  }

  // Get quiz progress (answered questions count)
  int getAnsweredQuestionsCount() {
    return state.whenOrNull(
          data: (quiz) {
            if (quiz == null) return 0;
            return quiz.questions.where((q) => q.isAnswered).length;
          },
        ) ??
        0;
  }
}

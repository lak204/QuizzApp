import 'package:flutter/foundation.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';
import 'package:simple_quiz_app/view_models/quiz/create_quiz_viewmodel.dart';

/// ViewModel for editing an existing quiz
class EditQuizViewModel extends ChangeNotifier {
  final QuizRepository _repository;
  final int quizId;

  bool isLoading = false;
  String? errorMessage;

  // Reuse the question form data structure from CreateQuiz
  String title = '';
  String category = '';
  String difficulty = 'Easy';
  bool isPublic = false;
  List<QuestionFormData> questions = [];

  EditQuizViewModel({required QuizRepository repository, required this.quizId}) : _repository = repository;

  Future<void> initialize() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final quiz = await _repository.getQuizById(quizId);
      if (quiz == null) {
        errorMessage = 'Quiz not found';
        isLoading = false;
        notifyListeners();
        return;
      }
      final qs = await _repository.getQuestionsByQuizId(quizId);

      title = quiz.title;
      category = quiz.category ?? '';
      // Normalize difficulty to Supabase schema values: 'Easy'|'Medium'|'Hard'
      difficulty = _normalizeDifficulty(quiz.difficulty);
      isPublic = quiz.isPublic;
      questions = qs
          .map((q) => QuestionFormData(
                questionText: q.questionText,
                optionA: q.optionA,
                optionB: q.optionB,
                optionC: q.optionC,
                optionD: q.optionD,
                correctAnswer: q.correctAnswer,
              ))
          .toList();
      if (questions.isEmpty) {
        questions = [QuestionFormData()];
      }
    } catch (e) {
      errorMessage = 'Failed to load quiz: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void updateTitle(String value) {
    title = value;
    notifyListeners();
  }

  void updateCategory(String value) {
    category = value;
    notifyListeners();
  }

  void updateDifficulty(String value) {
    difficulty = value;
    notifyListeners();
  }

  void updateIsPublic(bool value) {
    isPublic = value;
    notifyListeners();
  }

  void updateQuestionText(int index, String text) {
    questions[index].questionText = text;
    notifyListeners();
  }

  void updateAnswerOption(int index, String option, String text) {
    switch (option.toUpperCase()) {
      case 'A':
        questions[index].optionA = text;
        break;
      case 'B':
        questions[index].optionB = text;
        break;
      case 'C':
        questions[index].optionC = text;
        break;
      case 'D':
        questions[index].optionD = text;
        break;
    }
    notifyListeners();
  }

  void setCorrectAnswer(int index, String answer) {
    questions[index].correctAnswer = answer;
    notifyListeners();
  }

  void addQuestion() {
    questions.add(QuestionFormData());
    notifyListeners();
  }

  void removeQuestion(int index) {
    if (questions.length > 1) {
      questions.removeAt(index);
      notifyListeners();
    }
  }

  Future<bool> saveEdits() async {
    // Basic validation
    if (title.trim().isEmpty) {
      errorMessage = 'Title is required';
      notifyListeners();
      return false;
    }
    final mappedQuestions = questions
        .map((qf) => Question(
              id: null,
              quizId: quizId,
              questionText: qf.questionText,
              optionA: qf.optionA,
              optionB: qf.optionB,
              optionC: qf.optionC,
              optionD: qf.optionD,
              correctAnswer: qf.correctAnswer,
            ))
        .toList();

    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final quiz = Quiz(
        id: quizId,
        title: title,
        description: null,
        category: category.isEmpty ? null : category,
        difficulty: difficulty, // 'Easy' | 'Medium' | 'Hard'
        creatorId: null,
        importedAt: DateTime.now(),
        isPublic: isPublic,
        questionCount: mappedQuestions.length,
      );
      await _repository.updateQuizWithQuestions(quiz, mappedQuestions);
      return true;
    } catch (e) {
      errorMessage = 'Failed to save edits: $e';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

String _normalizeDifficulty(String? value) {
  if (value == null) return 'Easy';
  final v = value.toLowerCase();
  if (v == 'easy') return 'Easy';
  if (v == 'medium' || v == 'med' || v == 'normal') return 'Medium';
  if (v == 'hard' || v == 'difficult') return 'Hard';
  // Fallback to capitalized first letter
  return value.isEmpty ? 'Easy' : (value[0].toUpperCase() + value.substring(1).toLowerCase());
}



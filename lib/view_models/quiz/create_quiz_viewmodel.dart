import 'package:flutter/material.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';
import 'package:simple_quiz_app/repository/quiz_repository_impl.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

/// ViewModel for managing quiz creation form state and operations
class CreateQuizViewModel extends ChangeNotifier {
  final QuizRepository _quizRepository;
  final AuthService? _authService;
  
  // Form state
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();
  String? _selectedCategory;
  String? _selectedDifficulty;
  bool _isPublic = false;
  List<String> _tags = [];
  
  // Questions management
  final List<QuestionFormData> _questions = [];
  
  // UI state
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  
  // Validation state
  final Map<String, String> _validationErrors = {};

  CreateQuizViewModel({QuizRepository? quizRepository, AuthService? authService})
      : _quizRepository = quizRepository ?? QuizRepositoryImpl(),
        _authService = authService {
    // Initialize with one empty question
    _addQuestion();
  }

  // Getters
  TextEditingController get titleController => _titleController;
  TextEditingController get descriptionController => _descriptionController;
  TextEditingController get tagsController => _tagsController;
  String? get selectedCategory => _selectedCategory;
  String? get selectedDifficulty => _selectedDifficulty;
  bool get isPublic => _isPublic;
  List<String> get tags => _tags;
  List<QuestionFormData> get questions => _questions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  Map<String, String> get validationErrors => _validationErrors;
  bool get hasQuestions => _questions.isNotEmpty;
  int get questionCount => _questions.length;

  // Predefined categories
  static const List<String> categories = [
    'Math',
    'Science',
    'Language',
    'History',
    'Geography',
    'General Knowledge',
    'Technology',
    'Sports',
    'Entertainment',
    'Custom',
  ];

  // Predefined difficulty levels
  static const List<String> difficultyLevels = [
    'Easy',
    'Medium',
    'Hard',
  ];

  /// Clear all messages
  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    _successMessage = null;
    notifyListeners();
  }

  /// Set success message
  void _setSuccess(String message) {
    _successMessage = message;
    _errorMessage = null;
    notifyListeners();
  }

  /// Set success message (for testing)
  void setSuccessMessage(String message) {
    _setSuccess(message);
  }

  /// Set category
  void setCategory(String? category) {
    _selectedCategory = category;
    _clearValidationError('category');
    notifyListeners();
  }

  /// Set difficulty
  void setDifficulty(String? difficulty) {
    _selectedDifficulty = difficulty;
    _clearValidationError('difficulty');
    notifyListeners();
  }

  /// Toggle quiz privacy (Public/Private)
  void togglePublic(bool value) {
    _isPublic = value;
    notifyListeners();
  }

  /// Parse and update tags from text input (comma-separated)
  void updateTagsFromText(String text) {
    _tags = _parseTagsFromInput(text);
    notifyListeners();
  }

  /// Add a single tag
  void addTag(String tag) {
    final trimmedTag = tag.trim().toLowerCase();
    if (trimmedTag.isNotEmpty && !_tags.contains(trimmedTag) && _tags.length < 10) {
      _tags.add(trimmedTag);
      _tagsController.text = _tags.join(', ');
      notifyListeners();
    }
  }

  /// Remove a tag
  void removeTag(String tag) {
    _tags.remove(tag);
    _tagsController.text = _tags.join(', ');
    notifyListeners();
  }

  /// Parse tags from comma-separated input
  List<String> _parseTagsFromInput(String input) {
    return input
        .split(',')
        .map((tag) => tag.trim().toLowerCase())
        .where((tag) => tag.isNotEmpty && tag.length <= 30)
        .toSet() // Remove duplicates
        .take(10) // Max 10 tags
        .toList();
  }

  /// Add a new question
  void addQuestion() {
    _addQuestion();
    notifyListeners();
  }

  void _addQuestion() {
    _questions.add(QuestionFormData());
  }

  /// Remove a question at index
  void removeQuestion(int index) {
    if (_questions.length > 1) {
      _questions.removeAt(index);
      _clearValidationError('questions');
      notifyListeners();
    }
  }

  /// Update question text
  void updateQuestionText(int index, String text) {
    if (index < _questions.length) {
      _questions[index].questionText = text;
      _clearValidationError('question_$index');
      notifyListeners();
    }
  }

  /// Update answer option
  void updateAnswerOption(int questionIndex, String option, String text) {
    if (questionIndex < _questions.length) {
      switch (option.toUpperCase()) {
        case 'A':
          _questions[questionIndex].optionA = text;
          break;
        case 'B':
          _questions[questionIndex].optionB = text;
          break;
        case 'C':
          _questions[questionIndex].optionC = text;
          break;
        case 'D':
          _questions[questionIndex].optionD = text;
          break;
      }
      _clearValidationError('question_$questionIndex');
      notifyListeners();
    }
  }

  /// Set correct answer for a question
  void setCorrectAnswer(int questionIndex, String answer) {
    if (questionIndex < _questions.length) {
      _questions[questionIndex].correctAnswer = answer;
      _clearValidationError('question_$questionIndex');
      notifyListeners();
    }
  }

  /// Clear validation error for a field
  void _clearValidationError(String field) {
    _validationErrors.remove(field);
  }

  /// Validate the entire form
  bool _validateForm() {
    _validationErrors.clear();
    bool isValid = true;

    // Validate title
    if (_titleController.text.trim().isEmpty) {
      _validationErrors['title'] = 'Quiz title is required';
      isValid = false;
    }

    // Validate category
    if (_selectedCategory == null || _selectedCategory!.isEmpty) {
      _validationErrors['category'] = 'Please select a category';
      isValid = false;
    }

    // Validate difficulty
    if (_selectedDifficulty == null || _selectedDifficulty!.isEmpty) {
      _validationErrors['difficulty'] = 'Please select a difficulty level';
      isValid = false;
    }

    // Validate questions
    for (int i = 0; i < _questions.length; i++) {
      final question = _questions[i];
      final questionKey = 'question_$i';
      
      if (question.questionText.trim().isEmpty) {
        _validationErrors[questionKey] = 'Question text is required';
        isValid = false;
      }
      
      if (question.optionA.trim().isEmpty ||
          question.optionB.trim().isEmpty ||
          question.optionC.trim().isEmpty ||
          question.optionD.trim().isEmpty) {
        _validationErrors[questionKey] = 'All answer options are required';
        isValid = false;
      }
      
      if (question.correctAnswer.isEmpty) {
        _validationErrors[questionKey] = 'Please select the correct answer';
        isValid = false;
      }
    }

    notifyListeners();
    return isValid;
  }

  /// Create and save the quiz
  Future<bool> createQuiz() async {
    try {
      _setLoading(true);
      _clearMessages();

      // Validate form
      if (!_validateForm()) {
        _setError('Please fix the validation errors before saving');
        return false;
      }

      // Get current user ID
      final currentUserId = _authService?.currentUser?.id;
      
      // Create quiz object
      final quiz = Quiz(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        category: _selectedCategory,
        difficulty: _selectedDifficulty,
        importedAt: DateTime.now(),
        questionCount: _questions.length,
        creatorId: currentUserId,
        isPublic: _isPublic,
        tags: _tags,
      );

      // Create question objects
      final questions = <Question>[];
      for (int i = 0; i < _questions.length; i++) {
        final questionData = _questions[i];
        questions.add(Question(
          quizId: 0, // Will be set by the repository
          questionText: questionData.questionText.trim(),
          optionA: questionData.optionA.trim(),
          optionB: questionData.optionB.trim(),
          optionC: questionData.optionC.trim(),
          optionD: questionData.optionD.trim(),
          correctAnswer: questionData.correctAnswer,
        ));
      }

      // Save quiz
      await _quizRepository.saveQuiz(quiz, questions);
      
      _setSuccess('Quiz created successfully!');
      return true;
    } catch (e) {
      _setError('Failed to create quiz: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Reset the form
  void resetForm() {
    _titleController.clear();
    _descriptionController.clear();
    _tagsController.clear();
    _selectedCategory = null;
    _selectedDifficulty = null;
    _isPublic = false;
    _tags.clear();
    _questions.clear();
    _addQuestion();
    _validationErrors.clear();
    _clearMessages();
    notifyListeners();
  }

  /// Clear all data
  void clearAllData() {
    resetForm();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }
}

/// Data class for managing question form data
class QuestionFormData {
  String questionText;
  String optionA;
  String optionB;
  String optionC;
  String optionD;
  String correctAnswer;

  QuestionFormData({
    this.questionText = '',
    this.optionA = '',
    this.optionB = '',
    this.optionC = '',
    this.optionD = '',
    this.correctAnswer = '',
  });

  /// Check if the question is valid
  bool get isValid {
    return questionText.trim().isNotEmpty &&
        optionA.trim().isNotEmpty &&
        optionB.trim().isNotEmpty &&
        optionC.trim().isNotEmpty &&
        optionD.trim().isNotEmpty &&
        correctAnswer.isNotEmpty;
  }

  /// Get all options as a list
  List<String> get options => [optionA, optionB, optionC, optionD];

  /// Get the correct option text
  String get correctOptionText {
    switch (correctAnswer.toUpperCase()) {
      case 'A':
        return optionA;
      case 'B':
        return optionB;
      case 'C':
        return optionC;
      case 'D':
        return optionD;
      default:
        return '';
    }
  }
}

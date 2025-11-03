import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/models/quiz_session.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';
import 'package:simple_quiz_app/repository/quiz_repository_impl.dart';
import 'package:simple_quiz_app/repository/quiz_repository_supabase.dart';

/// ViewModel for managing quiz session state and operations with auto-save
class QuizSessionViewModel extends ChangeNotifier {
  final QuizRepository _repository;
  final String? _userId;
  
  // State variables
  Quiz? _quiz;
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedAnswer;
  Map<int, String> _userAnswers = {}; // Track user answers for each question
  bool _isQuizCompleted = false; // Track if quiz is completed and results should be shown
  QuizSession? _currentSession; // Current quiz session for tracking
  String? _currentSessionUuid; // Supabase session id (UUID)
  
  // Auto-save timer
  Timer? _autoSaveTimer;
  bool _isSaving = false;

  QuizSessionViewModel({QuizRepository? repository, String? userId}) 
      : _repository = repository ?? QuizRepositoryImpl(),
        _userId = userId;
  
  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    super.dispose();
  }

  // Getters
  Quiz? get quiz => _quiz;
  List<Question> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get selectedAnswer => _selectedAnswer;
  Map<int, String> get userAnswers => Map.unmodifiable(_userAnswers);
  bool get isQuizCompleted => _isQuizCompleted;
  int? get currentSessionId => _currentSession?.id; // Get current session ID
  String? get currentSessionUuid => _currentSessionUuid;
  
  /// Get the current question
  Question? get currentQuestion {
    if (_questions.isEmpty || _currentQuestionIndex >= _questions.length) {
      return null;
    }
    return _questions[_currentQuestionIndex];
  }
  
  /// Get total number of questions
  int get totalQuestions => _questions.length;
  
  /// Get current question number (1-based)
  int get currentQuestionNumber => _currentQuestionIndex + 1;
  
  /// Check if there are more questions
  bool get hasNextQuestion => _currentQuestionIndex < _questions.length - 1;
  
  /// Check if there are previous questions
  bool get hasPreviousQuestion => _currentQuestionIndex > 0;
  
  /// Check if current question has been answered
  bool get isCurrentQuestionAnswered => _selectedAnswer != null;
  
  /// Check if quiz is ready for completion (all questions answered)
  bool get isReadyForCompletion => _userAnswers.length == _questions.length;
  
  /// Get the number of answered questions
  int get answeredQuestionsCount => _userAnswers.length;

  /// Initialize the quiz session with a quiz ID (with resume detection)
  Future<void> initializeQuiz(int quizId, {int? sessionId, bool forceNew = false}) async {
    _setLoading(true);
    _clearError();
    
    try {
      // Fetch quiz details
      _quiz = await _repository.getQuizById(quizId);
      if (_quiz == null) {
        _setError('Quiz not found');
        return;
      }
      
      // Fetch questions for the quiz
      _questions = await _repository.getQuestionsByQuizId(quizId);
      if (_questions.isEmpty) {
        _setError('No questions found for this quiz');
        return;
      }
      
      if (sessionId != null) {
        // Resume from specific session
        await _resumeFromSession(sessionId);
      } else if (!forceNew && _userId != null) {
        // Check for active session
        final activeSession = await _repository.getActiveQuizSession(quizId, _userId!);
        
        if (activeSession != null && activeSession.hasProgress) {
          // Found active session with progress - resume it
          await _resumeFromSession(activeSession.id!);
        } else {
          // No active session - start new
          await _startNewSession(quizId);
        }
      } else {
        // Force new session
        await _startNewSession(quizId);
      }
      
      // Start auto-save timer
      _startAutoSave();
      
    } catch (e) {
      _setError('Failed to load quiz: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Initialize the quiz session with Supabase UUIDs
  Future<void> initializeQuizSupabase(String quizUuid, {String? sessionUuid, bool forceNew = false}) async {
    _setLoading(true);
    _clearError();
    final supaRepo = QuizRepositorySupabase();
    try {
      // Fetch quiz details via Supabase
      _quiz = await supaRepo.getQuizByUuid(quizUuid);
      if (_quiz == null) {
        _setError('Quiz not found');
        return;
      }

      // Fetch questions via Supabase
      _questions = await supaRepo.getQuestionsByQuizUuid(quizUuid);
      if (_questions.isEmpty) {
        _setError('No questions found for this quiz');
        return;
      }

      if (sessionUuid != null) {
        // Resume from specific Supabase session
        final m = await supaRepo.fetchSession(sessionUuid);
        if (m != null) {
          _currentSessionUuid = sessionUuid;
          _currentQuestionIndex = (m['current_question_index'] as int?) ?? 0;
          final answers = (m['user_answers'] as Map?)?.map((k, v) => MapEntry(int.parse(k.toString()), v.toString())) ?? <int, String>{};
          _userAnswers = Map<int, String>.from(answers);
          _selectedAnswer = _userAnswers[_currentQuestionIndex];
          _isQuizCompleted = (m['is_completed'] as bool?) ?? false;
        }
      } else if (!forceNew && _userId != null) {
        // Create or resume active session for this quiz
        _currentSessionUuid = await supaRepo.createOrResumeSession(
          quizId: quizUuid,
          userId: _userId!,
          totalQuestions: _questions.length,
        );
        // Optionally fetch to restore progress
        final m = await supaRepo.fetchSession(_currentSessionUuid!);
        if (m != null) {
          _currentQuestionIndex = (m['current_question_index'] as int?) ?? 0;
          final answers = (m['user_answers'] as Map?)?.map((k, v) => MapEntry(int.parse(k.toString()), v.toString())) ?? <int, String>{};
          _userAnswers = Map<int, String>.from(answers);
          _selectedAnswer = _userAnswers[_currentQuestionIndex];
          _isQuizCompleted = (m['is_completed'] as bool?) ?? false;
        }
      } else {
        // Force new session
        if (_userId != null) {
          _currentSessionUuid = await supaRepo.createOrResumeSession(
            quizId: quizUuid,
            userId: _userId!,
            totalQuestions: _questions.length,
          );
        }
      }

      _startAutoSave();
    } catch (e) {
      _setError('Failed to load quiz: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  
  /// Resume from existing session
  Future<void> _resumeFromSession(int sessionId) async {
    final session = await _repository.getQuizSessionById(sessionId);
    if (session != null) {
      _currentSession = session;
      _currentQuestionIndex = session.currentQuestionIndex;
      _userAnswers = Map<int, String>.from(session.userAnswers);
      _selectedAnswer = _userAnswers[_currentQuestionIndex];
      _isQuizCompleted = false;
      
      if (kDebugMode) {
        print('✅ Resumed session: Question ${_currentQuestionIndex + 1}/${_questions.length}');
      }
    }
  }
  
  /// Start new quiz session
  Future<void> _startNewSession(int quizId) async {
    _currentQuestionIndex = 0;
    _userAnswers.clear();
    _selectedAnswer = null;
    _isQuizCompleted = false;
    await _saveQuizSession(quizId);
  }
  
  /// Save the current quiz session (for recent activity tracking)
  Future<void> _saveQuizSession(int quizId) async {
    try {
      final session = QuizSession(
        quizId: quizId,
        userId: _userId,
        startedAt: DateTime.now(),
        totalQuestions: _questions.length,
      );
      _currentSession = await _repository.saveQuizSession(session);
    } catch (e) {
      // Don't fail the quiz initialization if session saving fails
      if (kDebugMode) {
        print('Failed to save quiz session: $e');
      }
    }
  }

  /// Select an answer for the current question (with auto-save)
  void selectAnswer(String answer) {
    _selectedAnswer = answer;
    // Store the answer for the current question
    _userAnswers[_currentQuestionIndex] = answer;
    
    // Auto-save immediately when answer is selected
    _saveCurrentProgress();
    
    notifyListeners();
  }

  /// Move to the next question (with auto-save)
  void nextQuestion() {
    if (hasNextQuestion) {
      _currentQuestionIndex++;
      // Load previously selected answer for this question if it exists
      _selectedAnswer = _userAnswers[_currentQuestionIndex];
      
      // Save progress on navigation
      _saveCurrentProgress();
      
      notifyListeners();
    }
  }

  /// Move to the previous question (with auto-save)
  void previousQuestion() {
    if (hasPreviousQuestion) {
      _currentQuestionIndex--;
      // Load previously selected answer for this question if it exists
      _selectedAnswer = _userAnswers[_currentQuestionIndex];
      
      // Save progress on navigation
      _saveCurrentProgress();
      
      notifyListeners();
    }
  }
  
  /// Start auto-save timer (every 10 seconds)
  void _startAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _saveCurrentProgress(),
    );
  }
  
  /// Save current progress to database
  Future<void> _saveCurrentProgress() async {
    if (_quiz == null || _isSaving) return;
    
    _isSaving = true;
    try {
      if (_currentSessionUuid != null) {
        final supaRepo = QuizRepositorySupabase();
        await supaRepo.updateSessionProgress(
          sessionId: _currentSessionUuid!,
          currentQuestionIndex: _currentQuestionIndex,
          userAnswers: _userAnswers,
        );
      } else if (_currentSession != null) {
        await _repository.updateQuizSessionProgress(
          _currentSession!.id!,
          _currentQuestionIndex,
          _userAnswers,
        );
      }
      
      if (kDebugMode) {
        print('💾 Progress saved: Q${_currentQuestionIndex + 1}/${_questions.length}, ${_userAnswers.length} answered');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to auto-save progress: $e');
      }
    } finally {
      _isSaving = false;
    }
  }

  /// Reset the quiz session (and cancel auto-save)
  void reset() {
    _autoSaveTimer?.cancel();
    _quiz = null;
    _questions = [];
    _currentQuestionIndex = 0;
    _selectedAnswer = null;
    _userAnswers.clear();
    _isQuizCompleted = false;
    _currentSession = null;
    _clearError();
    notifyListeners();
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    _errorMessage = null;
  }
  
  /// Complete the quiz and show results
  Future<void> completeQuiz() async {
    if (isReadyForCompletion) {
      // Stop auto-save timer
      _autoSaveTimer?.cancel();
      
      _isQuizCompleted = true;
      
      // Update the quiz session with completion data
      await _updateQuizSessionCompletion();
      
      notifyListeners();
    }
  }
  
  /// Update the quiz session with completion data
  Future<void> _updateQuizSessionCompletion() async {
    if (_quiz == null) return;
    
    try {
      if (_currentSessionUuid != null) {
        final supaRepo = QuizRepositorySupabase();
        await supaRepo.updateSessionProgress(
          sessionId: _currentSessionUuid!,
          currentQuestionIndex: _currentQuestionIndex,
          userAnswers: _userAnswers,
          score: calculateScore(),
          complete: true,
        );
      } else if (_currentSession != null) {
        final updatedSession = _currentSession!.copyWith(
          completedAt: DateTime.now(),
          score: calculateScore(),
          totalQuestions: _questions.length,
          currentQuestionIndex: _currentQuestionIndex,
          userAnswers: _userAnswers,
          lastUpdatedAt: DateTime.now(),
        );
        await _repository.saveQuizSession(updatedSession);
      }
      
      if (kDebugMode) {
        print('✅ Quiz completed: Score ${calculateScore()}/${_questions.length}');
      }
    } catch (e) {
      // Don't fail the quiz completion if session update fails
      if (kDebugMode) {
        print('Failed to update quiz session: $e');
      }
    }
  }
  
  /// Retry the quiz (reset to beginning)
  void retryQuiz() {
    if (_quiz != null) {
      _currentQuestionIndex = 0;
      _selectedAnswer = null;
      _userAnswers.clear();
      _isQuizCompleted = false;
      _clearError();
      notifyListeners();
    }
  }
  
  /// Navigate back to quiz list (reset everything)
  void backToQuizList() {
    reset();
  }
  
  /// Calculate the quiz score based on user answers
  int calculateScore() {
    if (_questions.isEmpty) return 0;
    
    int correctAnswers = 0;
    for (int i = 0; i < _questions.length; i++) {
      final userAnswer = _userAnswers[i];
      final correctAnswer = _questions[i].correctAnswer.toUpperCase();
      if (userAnswer != null && userAnswer.toUpperCase() == correctAnswer) {
        correctAnswers++;
      }
    }
    return correctAnswers;
  }
  
  /// Get the percentage score
  double getScorePercentage() {
    if (_questions.isEmpty) return 0.0;
    return (calculateScore() / _questions.length) * 100;
  }
  
  /// Get score as a fraction string (e.g., "8 / 10")
  String getScoreFraction() {
    if (_questions.isEmpty) return "0 / 0";
    return "${calculateScore()} / ${_questions.length}";
  }
  
  /// Get score as a percentage string (e.g., "80%")
  String getScorePercentageString() {
    return "${getScorePercentage().toStringAsFixed(1)}%";
  }
  
  /// Get a motivational message based on score
  String getScoreMessage() {
    final percentage = getScorePercentage();
    if (percentage >= 90) {
      return 'Excellent work! 🎉';
    } else if (percentage >= 80) {
      return 'Great job! 👍';
    } else if (percentage >= 70) {
      return 'Good effort! 👏';
    } else if (percentage >= 60) {
      return 'Not bad, keep practicing! 💪';
    } else {
      return 'Keep studying and try again! 📚';
    }
  }
  
  // =====================================================
  // NEW: Wrong Answers Tracking
  // =====================================================
  
  /// Get list of wrong answers with questions
  List<Map<String, dynamic>> getWrongAnswers() {
    final wrongAnswers = <Map<String, dynamic>>[];
    
    for (int i = 0; i < _questions.length; i++) {
      final userAnswer = _userAnswers[i];
      final question = _questions[i];
      final correctAnswer = question.correctAnswer.toUpperCase();
      
      if (userAnswer != null && userAnswer.toUpperCase() != correctAnswer) {
        wrongAnswers.add({
          'questionIndex': i,
          'question': question,
          'userAnswer': userAnswer,
          'correctAnswer': correctAnswer,
        });
      }
    }
    
    return wrongAnswers;
  }
  
  /// Check if there are any wrong answers
  bool get hasWrongAnswers => getWrongAnswers().isNotEmpty;
  
  /// Get count of wrong answers
  int get wrongAnswersCount => getWrongAnswers().length;
  
  /// Get count of correct answers
  int get correctAnswersCount => calculateScore();

  /// Set error message from external caller (UI, etc)
  void setError(String message) {
    _setError(message);
  }
}

import 'package:flutter/material.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';
import 'package:simple_quiz_app/repository/quiz_repository_impl.dart';

/// ViewModel for managing quiz list screen state and operations
class QuizListViewModel extends ChangeNotifier {
  final QuizRepository _quizRepository;
  
  // State variables
  List<Quiz> _quizzes = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  QuizListViewModel({QuizRepository? quizRepository})
      : _quizRepository = quizRepository ?? QuizRepositoryImpl();

  // Getters
  List<Quiz> get quizzes => _quizzes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get hasQuizzes => _quizzes.isNotEmpty;
  int get quizCount => _quizzes.length;

  /// Clear all messages
  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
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

  /// Fetch all quizzes from the repository
  Future<void> fetchQuizzes() async {
    try {
      _setLoading(true);
      _clearMessages();

      final quizzes = await _quizRepository.getAllQuizzes();
      _quizzes = quizzes;
      
      if (quizzes.isEmpty) {
        _setSuccess('No quizzes found. Import an Excel file to get started!');
      } else {
        _clearMessages(); // Clear any previous messages when we have data
      }
    } catch (e) {
      _setError('Failed to load quizzes: ${e.toString()}');
      _quizzes = [];
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh the quiz list (useful when returning from import)
  Future<void> refreshQuizzes() async {
    await fetchQuizzes();
  }

  /// Delete a quiz by ID
  Future<void> deleteQuiz(int quizId) async {
    try {
      _setLoading(true);
      _clearMessages();

      await _quizRepository.deleteQuiz(quizId);
      
      // Remove the quiz from the local list
      _quizzes.removeWhere((quiz) => quiz.id == quizId);
      
      _setSuccess('Quiz deleted successfully');
    } catch (e) {
      _setError('Failed to delete quiz: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Get quiz statistics
  Future<Map<String, int>> getQuizStatistics() async {
    try {
      final quizCount = await _quizRepository.getQuizCount();
      final totalQuestions = await _quizRepository.getTotalQuestionCount();
      
      return {
        'quizCount': quizCount,
        'totalQuestions': totalQuestions,
      };
    } catch (e) {
      debugPrint('Failed to get quiz statistics: $e');
      return {
        'quizCount': 0,
        'totalQuestions': 0,
      };
    }
  }

  /// Clear all data (for testing purposes)
  Future<void> clearAllData() async {
    try {
      _setLoading(true);
      _clearMessages();

      // This would typically be done through the repository
      // For now, we'll just clear the local list
      _quizzes.clear();
      
      _setSuccess('All data cleared');
    } catch (e) {
      _setError('Failed to clear data: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Reset all state
  void reset() {
    _quizzes.clear();
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<void> fetchUserQuizzes(String userId) async {
    try {
      _setLoading(true);
      _clearMessages();
      final quizzes = await _quizRepository.getUserQuizzes(userId);
      _quizzes = quizzes;
      if (quizzes.isEmpty) {
        _setSuccess('No quizzes found for this user.');
      } else {
        _clearMessages();
      }
    } catch (e) {
      _setError('Failed to load user quizzes:  [${e.toString()}');
      _quizzes = [];
    } finally {
      _setLoading(false);
    }
  }

  Future<void> searchQuizzes(String keyword) async {
    try {
      _setLoading(true);
      _clearMessages();
      final quizzes = await _quizRepository.searchQuizzes(keyword);
      _quizzes = quizzes;
      if (quizzes.isEmpty) {
        _setSuccess('No quizzes found matching "$keyword".');
      } else {
        _clearMessages();
      }
    } catch (e) {
      _setError('Failed to search quizzes: ${e.toString()}');
      _quizzes = [];
    } finally {
      _setLoading(false);
    }
  }

  // Chức năng filter lại dữ liệu quizzes đã được fetch theo search keyword (chỉ dùng cho Private filter)
  void filterQuizzesByKeyword(String keyword) {
    final lower = keyword.toLowerCase();
    _quizzes = _quizzes.where((q) => q.title.toLowerCase().contains(lower)).toList();
    notifyListeners();
  }

  QuizRepository get quizRepository => _quizRepository;
}

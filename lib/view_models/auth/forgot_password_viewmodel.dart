import 'package:flutter/foundation.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

/// ViewModel for handling forgot password logic and state management
class ForgotPasswordViewModel extends ChangeNotifier {
  final AuthService _authService;
  
  ForgotPasswordViewModel({AuthService? authService}) 
      : _authService = authService ?? AuthService();

  // Form fields
  String _email = '';
  
  // State management
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSuccess = false;
  String? _successMessage;
  
  // Validation states
  bool _isEmailValid = false;
  
  // Getters
  String get email => _email;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSuccess => _isSuccess;
  String? get successMessage => _successMessage;
  bool get isEmailValid => _isEmailValid;
  bool get isFormValid => _isEmailValid;
  
  /// Update email and validate
  void updateEmail(String email) {
    _email = email.trim();
    _isEmailValid = _validateEmail(_email);
    _clearError();
    _clearSuccess();
    notifyListeners();
  }
  
  /// Validate email format
  bool _validateEmail(String email) {
    if (email.isEmpty) return false;
    return RegExp(r'^[\w\-\.\+]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  
  /// Get email validation error message
  String? getEmailError() {
    if (_email.isEmpty) return 'Please enter your email';
    if (!_isEmailValid) {
      return 'Please enter a valid email address';
    }
    return null;
  }
  
  /// Clear error message
  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
    }
  }
  
  /// Clear success state
  void _clearSuccess() {
    if (_isSuccess) {
      _isSuccess = false;
      _successMessage = null;
    }
  }
  
  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    _isSuccess = false;
    _successMessage = null;
    notifyListeners();
  }
  
  /// Set success state
  void _setSuccess(String message) {
    _isSuccess = true;
    _successMessage = message;
    _errorMessage = null;
    notifyListeners();
  }
  
  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  /// Send password reset email
  Future<bool> sendResetEmail() async {
    if (!isFormValid) {
      _setError('Please enter a valid email address');
      return false;
    }
    
    _setLoading(true);
    _clearError();
    _clearSuccess();
    
    try {
      final result = await _authService.sendPasswordResetEmail(email: _email);
      
      if (result.success) {
        _setSuccess('Password reset email sent successfully! Please check your inbox and follow the instructions to reset your password.');
        return true;
      } else {
        _setError(result.errorMessage ?? 'Failed to send reset email. Please try again.');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      if (kDebugMode) {
        print('Password reset error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Reset form
  void resetForm() {
    _email = '';
    _isEmailValid = false;
    _isLoading = false;
    _errorMessage = null;
    _isSuccess = false;
    _successMessage = null;
    notifyListeners();
  }
}

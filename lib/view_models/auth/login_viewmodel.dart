import 'package:flutter/foundation.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

/// ViewModel for handling user login logic and state management
class LoginViewModel extends ChangeNotifier {
  final AuthService _authService;
  
  LoginViewModel({AuthService? authService}) 
      : _authService = authService ?? AuthService();

  // Form fields
  String _email = '';
  String _password = '';
  
  // State management
  bool _isLoading = false;
  String? _errorMessage;
  
  // Validation states
  bool _isEmailValid = false;
  bool _isPasswordValid = false;
  
  // Getters
  String get email => _email;
  String get password => _password;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isEmailValid => _isEmailValid;
  bool get isPasswordValid => _isPasswordValid;
  bool get isFormValid => _isEmailValid && _isPasswordValid;
  
  /// Update email and validate
  void updateEmail(String email) {
    _email = email.trim();
    _isEmailValid = _validateEmail(_email);
    _clearError();
    notifyListeners();
  }
  
  /// Update password and validate
  void updatePassword(String password) {
    _password = password;
    _isPasswordValid = _validatePassword(_password);
    _clearError();
    notifyListeners();
  }
  
  /// Validate email format
  bool _validateEmail(String email) {
    if (email.isEmpty) return false;
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  
  /// Validate password (basic validation for login)
  bool _validatePassword(String password) {
    return password.isNotEmpty;
  }
  
  /// Get email validation error message
  String? getEmailError() {
    if (_email.isEmpty) return 'Please enter your email';
    if (!_isEmailValid) {
      return 'Please enter a valid email address';
    }
    return null;
  }
  
  /// Get password validation error message
  String? getPasswordError() {
    if (_password.isEmpty) return 'Please enter your password';
    return null;
  }
  
  /// Clear error message
  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
    }
  }
  
  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }
  
  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  /// Sign in user with email and password
  Future<bool> signInUser() async {
    if (!isFormValid) {
      _setError('Please fill in all fields correctly');
      return false;
    }
    
    _setLoading(true);
    _clearError();
    
    try {
      final result = await _authService.signInUser(
        email: _email,
        password: _password,
      );
      
      if (result.success) {
        // Sign in successful
        return true;
      } else {
        _setError(result.errorMessage ?? 'Sign in failed. Please try again.');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      if (kDebugMode) {
        print('Sign in error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Reset form
  void resetForm() {
    _email = '';
    _password = '';
    _isEmailValid = false;
    _isPasswordValid = false;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
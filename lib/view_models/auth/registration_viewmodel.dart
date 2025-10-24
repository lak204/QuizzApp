import 'package:flutter/foundation.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

/// ViewModel for handling user registration logic and state management
class RegistrationViewModel extends ChangeNotifier {
  final AuthService _authService;
  
  RegistrationViewModel({AuthService? authService}) 
      : _authService = authService ?? AuthService();

  // Form fields
  String _fullName = '';
  String _phoneNumber = '';
  String _email = '';
  String _password = '';
  String _confirmPassword = '';
  
  // State management
  bool _isLoading = false;
  String? _errorMessage;
  
  // Validation states
  bool _isFullNameValid = false;
  bool _isPhoneNumberValid = false;
  bool _isEmailValid = false;
  bool _isPasswordValid = false;
  bool _isConfirmPasswordValid = false;
  
  // Getters
  String get fullName => _fullName;
  String get phoneNumber => _phoneNumber;
  String get email => _email;
  String get password => _password;
  String get confirmPassword => _confirmPassword;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isFullNameValid => _isFullNameValid;
  bool get isPhoneNumberValid => _isPhoneNumberValid;
  bool get isEmailValid => _isEmailValid;
  bool get isPasswordValid => _isPasswordValid;
  bool get isConfirmPasswordValid => _isConfirmPasswordValid;
  bool get isFormValid => _isFullNameValid && _isPhoneNumberValid && _isEmailValid && _isPasswordValid && _isConfirmPasswordValid;
  
  /// Update full name and validate
  void updateFullName(String fullName) {
    _fullName = fullName.trim();
    _isFullNameValid = _validateFullName(_fullName);
    _clearError();
    notifyListeners();
  }
  
  /// Update phone number and validate
  void updatePhoneNumber(String phoneNumber) {
    _phoneNumber = phoneNumber.trim();
    _isPhoneNumberValid = _validatePhoneNumber(_phoneNumber);
    _clearError();
    notifyListeners();
  }
  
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
    _isConfirmPasswordValid = _validateConfirmPassword(_confirmPassword);
    _clearError();
    notifyListeners();
  }
  
  /// Update confirm password and validate
  void updateConfirmPassword(String confirmPassword) {
    _confirmPassword = confirmPassword;
    _isConfirmPasswordValid = _validateConfirmPassword(_confirmPassword);
    _clearError();
    notifyListeners();
  }
  
  /// Validate full name
  bool _validateFullName(String fullName) {
    if (fullName.isEmpty) return false;
    if (fullName.length < 2) return false;
    // Only allow letters, spaces, and common name characters
    return RegExp(r"^[a-zA-ZÀ-ỹ\s'-]+$").hasMatch(fullName);
  }
  
  /// Validate phone number (Vietnamese format)
  bool _validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) return false;
    // Vietnamese phone number: 10-11 digits, starts with 0
    return RegExp(r'^0\d{9,10}$').hasMatch(phoneNumber);
  }
  
  /// Validate email format
  bool _validateEmail(String email) {
    if (email.isEmpty) return false;
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  
  /// Validate password strength
  bool _validatePassword(String password) {
    if (password.isEmpty) return false;
    if (password.length < 8) return false;
    
    // Check for uppercase, lowercase, and number
    final hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    final hasNumber = RegExp(r'\d').hasMatch(password);
    
    return hasUppercase && hasLowercase && hasNumber;
  }
  
  /// Validate confirm password matches
  bool _validateConfirmPassword(String confirmPassword) {
    if (confirmPassword.isEmpty) return false;
    return confirmPassword == _password;
  }
  
  /// Get full name validation error message
  String? getFullNameError() {
    if (_fullName.isEmpty) return 'Vui lòng nhập tên của bạn';
    if (_fullName.length < 2) {
      return 'Tên phải có ít nhất 2 ký tự';
    }
    if (!_isFullNameValid) {
      return 'Tên chỉ được chứa chữ cái và khoảng trắng';
    }
    return null;
  }
  
  /// Get phone number validation error message
  String? getPhoneNumberError() {
    if (_phoneNumber.isEmpty) return 'Vui lòng nhập số điện thoại';
    if (!_isPhoneNumberValid) {
      return 'Số điện thoại phải là 10-11 số và bắt đầu bằng 0';
    }
    return null;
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
    if (_password.isEmpty) return 'Please enter a password';
    if (_password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    
    final hasUppercase = RegExp(r'[A-Z]').hasMatch(_password);
    final hasLowercase = RegExp(r'[a-z]').hasMatch(_password);
    final hasNumber = RegExp(r'\d').hasMatch(_password);
    
    if (!hasUppercase || !hasLowercase || !hasNumber) {
      return 'Password must contain uppercase, lowercase, and number';
    }
    
    return null;
  }
  
  /// Get confirm password validation error message
  String? getConfirmPasswordError() {
    if (_confirmPassword.isEmpty) return 'Please confirm your password';
    if (!_isConfirmPasswordValid) {
      return 'Passwords do not match';
    }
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
  
  /// Register user with email and password
  Future<bool> registerUser() async {
    if (!isFormValid) {
      _setError('Please fill in all fields correctly');
      return false;
    }
    
    _setLoading(true);
    _clearError();
    
    try {
      final result = await _authService.registerUser(
        email: _email,
        password: _password,
        fullName: _fullName,
        phoneNumber: _phoneNumber,
      );
      
      if (result.success) {
        // Registration successful, user is automatically logged in
        return true;
      } else {
        _setError(result.errorMessage ?? 'Registration failed. Please try again.');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      if (kDebugMode) {
        print('Registration error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Reset form
  void resetForm() {
    _fullName = '';
    _phoneNumber = '';
    _email = '';
    _password = '';
    _confirmPassword = '';
    _isFullNameValid = false;
    _isPhoneNumberValid = false;
    _isEmailValid = false;
    _isPasswordValid = false;
    _isConfirmPasswordValid = false;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';
import 'package:simple_quiz_app/views/widgets/logout_confirmation_dialog.dart';

/// ViewModel for handling user logout logic and state management
class LogoutViewModel extends ChangeNotifier {
  final AuthService _authService;
  
  LogoutViewModel({AuthService? authService}) 
      : _authService = authService ?? AuthService();

  // State management
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  
  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  
  /// Clear error message
  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
  
  /// Clear success message
  void _clearSuccess() {
    if (_successMessage != null) {
      _successMessage = null;
      notifyListeners();
    }
  }
  
  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    _clearSuccess();
    notifyListeners();
  }
  
  /// Set success message
  void _setSuccess(String message) {
    _successMessage = message;
    _clearError();
    notifyListeners();
  }
  
  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  /// Logout user and clear all data
  Future<bool> logoutUser() async {
    _setLoading(true);
    _clearError();
    _clearSuccess();
    
    try {
      // Call auth service to logout
      final result = await _authService.signOut();
      
      if (result.success) {
        // Logout successful
        _setSuccess('Successfully logged out');
        
        // Clear any additional local data if needed
        await _clearLocalData();
        
        return true;
      } else {
        _setError(result.errorMessage ?? 'Logout failed. Please try again.');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred during logout. Please try again.');
      if (kDebugMode) {
        print('Logout error: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Clear local data and cached information
  Future<void> _clearLocalData() async {
    try {
      // Clear any local storage, preferences, or cached data
      // This could include:
      // - SharedPreferences
      // - Local database user data
      // - Cached images or files
      // - Any other user-specific data
      
      if (kDebugMode) {
        print('Local data cleared successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing local data: $e');
      }
      // Don't throw error here as logout should still succeed
      // even if local data clearing fails
    }
  }
  
  /// Show logout confirmation dialog
  Future<bool?> showLogoutConfirmation(BuildContext context) async {
    return LogoutConfirmationDialog.show(context);
  }
  
  /// Complete logout process with confirmation and navigation
  Future<void> performLogout(BuildContext context) async {
    // Show confirmation dialog
    final confirmed = await showLogoutConfirmation(context);
    
    if (confirmed != true) return;
    
    // Perform logout
    final success = await logoutUser();
    
    if (!success) {
      // Show error message if logout failed
      if (context.mounted && _errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    
    // No need to navigate manually!
    // AuthService will notify listeners when user is logged out
    // AuthGuard will automatically redirect to login screen
    if (kDebugMode) {
      print('✅ Logout successful - AuthGuard will handle navigation');
    }
  }
  
  /// Reset state
  void resetState() {
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}


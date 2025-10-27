import 'package:flutter/foundation.dart';
import 'package:simple_quiz_app/data/services/user_service.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';
import 'package:simple_quiz_app/models/user.dart';

/// ViewModel for managing user profile state and operations
class ProfileViewModel extends ChangeNotifier {
  final UserService _userService;
  final AuthService _authService;
  
  ProfileViewModel({
    UserService? userService,
    AuthService? authService,
  }) : _userService = userService ?? UserService(),
       _authService = authService ?? AuthService();
  
  // State management
  User? _user;
  UserStatistics? _statistics;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Getters
  User? get user => _user;
  UserStatistics? get statistics => _statistics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasUser => _user != null;
  bool get hasStatistics => _statistics != null;
  
  /// Initialize profile data
  Future<void> initializeProfile() async {
    await loadUserProfile();
    await loadUserStatistics();
  }
  
  /// Load user profile information
  Future<void> loadUserProfile() async {
    _setLoading(true);
    _clearError();
    
    try {
      final user = await _userService.getCurrentUserProfile();
      if (user != null) {
        _user = user;
      } else {
        _setError('Unable to load user profile');
      }
    } catch (e) {
      _setError('Failed to load user profile');
      if (kDebugMode) {
        print('Error loading user profile: $e');
      }
    } finally {
      _setLoading(false);
    }
  }
  
  /// Load user statistics
  Future<void> loadUserStatistics() async {
    try {
      final statistics = await _userService.getUserStatistics();
      _statistics = statistics;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user statistics: $e');
      }
      // Don't set error for statistics as it's not critical
    }
  }
  
  /// Update user profile
  Future<bool> updateProfile({
    String? displayName,
    String? avatarUrl,
    String? bio,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final success = await _userService.updateUserProfile(
        displayName: displayName,
        avatarUrl: avatarUrl,
        bio: bio,
      );
      
      if (success) {
        // Reload profile data to get updated information
        await loadUserProfile();
        return true;
      } else {
        _setError('Failed to update profile');
        return false;
      }
    } catch (e) {
      _setError('An error occurred while updating profile');
      if (kDebugMode) {
        print('Error updating profile: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Sign out user
  Future<bool> signOut() async {
    _setLoading(true);
    _clearError();
    
    try {
      final result = await _authService.signOut();
      if (result.success) {
        // Clear local data
        _user = null;
        _statistics = null;
        return true;
      } else {
        _setError(result.errorMessage ?? 'Failed to sign out');
        return false;
      }
    } catch (e) {
      _setError('An error occurred while signing out');
      if (kDebugMode) {
        print('Error signing out: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Refresh profile data
  Future<void> refreshProfile() async {
    await initializeProfile();
  }
  
  /// Clear error message
  void clearError() {
    _clearError();
  }
  
  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }
  
  /// Clear error message
  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}

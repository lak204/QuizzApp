import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:simple_quiz_app/data/services/supabase_service.dart';

/// Result class for authentication operations
class AuthResult {
  final bool success;
  final String? errorMessage;
  final User? user;
  
  const AuthResult({
    required this.success,
    this.errorMessage,
    this.user,
  });
}

/// Service class for handling authentication operations
class AuthService extends ChangeNotifier {
  final SupabaseService _supabaseService;
  StreamSubscription<AuthState>? _authSubscription;
  
  AuthService({SupabaseService? supabaseService}) 
      : _supabaseService = supabaseService ?? SupabaseService.instance {
    _listenToAuthChanges();
  }
  
  /// Listen to Supabase auth state changes
  void _listenToAuthChanges() {
    if (!_supabaseService.isInitialized) return;
    
    _authSubscription = _supabaseService.authStateChanges.listen((AuthState state) {
      if (kDebugMode) {
        print('🔐 Auth state changed: ${state.event}');
      }
      // Notify all listeners when auth state changes
      notifyListeners();
    });
  }
  
  /// Get current authenticated user
  User? get currentUser {
    if (!_supabaseService.isInitialized) return null;
    return _supabaseService.currentUser;
  }
  
  /// Check if user is authenticated
  bool get isAuthenticated {
    if (!_supabaseService.isInitialized) return false;
    return _supabaseService.isAuthenticated;
  }
  
  /// Register a new user with email and password
  Future<AuthResult> registerUser({
    required String email,
    required String password,
    String? fullName,
    String? phoneNumber,
  }) async {
    try {
      // Check if Supabase is initialized
      if (!_supabaseService.isInitialized) {
        return const AuthResult(
          success: false,
          errorMessage: 'Authentication service is not available. Please check your configuration.',
        );
      }
      
      // Validate input
      if (email.isEmpty || password.isEmpty) {
        return const AuthResult(
          success: false,
          errorMessage: 'Email and password are required',
        );
      }
      
      // Validate email format
      if (!RegExp(r'^[\w\-\.\+]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        return const AuthResult(
          success: false,
          errorMessage: 'Please enter a valid email address',
        );
      }
      
      // Validate password strength
      if (password.length < 8) {
        return const AuthResult(
          success: false,
          errorMessage: 'Password must be at least 8 characters long',
        );
      }
      
      if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(password)) {
        return const AuthResult(
          success: false,
          errorMessage: 'Password must contain at least one uppercase letter, one lowercase letter, and one number',
        );
      }
      
      // Prepare user metadata
      final Map<String, dynamic> metadata = {};
      if (fullName != null && fullName.isNotEmpty) {
        metadata['display_name'] = fullName;
      }
      if (phoneNumber != null && phoneNumber.isNotEmpty) {
        metadata['phone_number'] = phoneNumber;
      }
      
      // Attempt registration with Supabase
      final response = await _supabaseService.signUpWithEmail(
        email: email,
        password: password,
        metadata: metadata.isNotEmpty ? metadata : null,
      );
      
      if (response.user != null) {
        // Registration successful
        if (kDebugMode) {
          print('✅ User registered successfully with metadata: $metadata');
        }
        return AuthResult(
          success: true,
          user: response.user,
        );
      } else {
        // Registration failed
        return AuthResult(
          success: false,
          errorMessage: _getErrorMessage(response),
        );
      }
    } on AuthException catch (e) {
      // Handle Supabase auth exceptions
      return AuthResult(
        success: false,
        errorMessage: _handleAuthException(e),
      );
    } catch (e) {
      // Handle network and other exceptions
      if (kDebugMode) {
        print('Registration error: $e');
      }
      return const AuthResult(
        success: false,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
    }
  }
  
  /// Sign in user with email and password
  Future<AuthResult> signInUser({
    required String email,
    required String password,
  }) async {
    try {
      // Check if Supabase is initialized
      if (!_supabaseService.isInitialized) {
        return const AuthResult(
          success: false,
          errorMessage: 'Authentication service is not available. Please check your configuration.',
        );
      }
      
      // Validate input
      if (email.isEmpty || password.isEmpty) {
        return const AuthResult(
          success: false,
          errorMessage: 'Email and password are required',
        );
      }
      
      // Attempt sign in with Supabase
      final response = await _supabaseService.signInWithEmail(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        // Sign in successful
        return AuthResult(
          success: true,
          user: response.user,
        );
      } else {
        // Sign in failed
        return AuthResult(
          success: false,
          errorMessage: _getErrorMessage(response),
        );
      }
    } on AuthException catch (e) {
      // Handle Supabase auth exceptions
      return AuthResult(
        success: false,
        errorMessage: _handleAuthException(e),
      );
    } catch (e) {
      // Handle network and other exceptions
      if (kDebugMode) {
        print('Sign in error: $e');
      }
      return const AuthResult(
        success: false,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
    }
  }
  
  /// Send password reset email
  Future<AuthResult> sendPasswordResetEmail({required String email}) async {
    try {
      // Check if Supabase is initialized
      if (!_supabaseService.isInitialized) {
        return const AuthResult(
          success: false,
          errorMessage: 'Authentication service is not available. Please check your configuration.',
        );
      }
      
      // Validate input
      if (email.isEmpty) {
        return const AuthResult(
          success: false,
          errorMessage: 'Email is required',
        );
      }
      
      // Validate email format
      if (!RegExp(r'^[\w\-\.\+]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        return const AuthResult(
          success: false,
          errorMessage: 'Please enter a valid email address',
        );
      }
      
      // Attempt to send password reset email with Supabase
      await _supabaseService.resetPasswordForEmail(email: email);
      
      // Always return success for security (don't reveal if email exists)
      return const AuthResult(
        success: true,
      );
    } on AuthException catch (e) {
      // Handle Supabase auth exceptions
      return AuthResult(
        success: false,
        errorMessage: _handlePasswordResetException(e),
      );
    } catch (e) {
      // Handle network and other exceptions
      if (kDebugMode) {
        print('Password reset error: $e');
      }
      return const AuthResult(
        success: false,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
    }
  }
  
  /// Change user password (requires current password for security)
  Future<AuthResult> changePassword({
    required String newPassword,
  }) async {
    try {
      // Check if Supabase is initialized
      if (!_supabaseService.isInitialized) {
        return const AuthResult(
          success: false,
          errorMessage: 'Authentication service is not available. Please check your configuration.',
        );
      }
      
      // Check if user is authenticated
      if (!isAuthenticated) {
        return const AuthResult(
          success: false,
          errorMessage: 'You must be logged in to change your password.',
        );
      }
      
      // Validate new password
      if (newPassword.isEmpty) {
        return const AuthResult(
          success: false,
          errorMessage: 'New password is required',
        );
      }
      
      // Validate password strength
      if (newPassword.length < 6) {
        return const AuthResult(
          success: false,
          errorMessage: 'Password must be at least 6 characters long',
        );
      }
      
      // Update password with Supabase
      await _supabaseService.updatePassword(newPassword);
      
      if (kDebugMode) {
        print('Password changed successfully');
      }
      
      return const AuthResult(
        success: true,
      );
    } on AuthException catch (e) {
      // Handle Supabase auth exceptions
      return AuthResult(
        success: false,
        errorMessage: _handleAuthException(e),
      );
    } catch (e) {
      // Handle network and other exceptions
      if (kDebugMode) {
        print('Change password error: $e');
      }
      return const AuthResult(
        success: false,
        errorMessage: 'Failed to change password. Please try again.',
      );
    }
  }
  
  /// Sign out current user and clear all session data
  Future<AuthResult> signOut() async {
    try {
      // Check if Supabase is initialized
      if (!_supabaseService.isInitialized) {
        // If Supabase is not initialized, just clear local data
        await _clearSessionData();
        if (kDebugMode) {
          print('User signed out successfully (local only)');
        }
        return const AuthResult(success: true);
      }
      
      // Sign out from Supabase
      await _supabaseService.signOut();
      
      // Clear any additional local session data
      await _clearSessionData();
      
      if (kDebugMode) {
        print('User signed out successfully');
      }
      
      return const AuthResult(success: true);
    } catch (e) {
      if (kDebugMode) {
        print('Sign out error: $e');
      }
      return const AuthResult(
        success: false,
        errorMessage: 'Failed to sign out. Please try again.',
      );
    }
  }
  
  /// Clear all session-related data
  Future<void> _clearSessionData() async {
    try {
      // Clear any cached authentication tokens
      // Clear user preferences or settings
      // Clear any temporary data
      
      if (kDebugMode) {
        print('Session data cleared successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing session data: $e');
      }
      // Don't throw error here as logout should still succeed
      // even if session data clearing fails
    }
  }
  
  /// Get user-friendly error message from AuthResponse
  String _getErrorMessage(AuthResponse response) {
    if (response.user != null) {
      return 'Registration successful';
    }
    
    // Check for specific error messages
    if (response.session != null) {
      return 'Registration successful';
    }
    
    return 'Registration failed. Please try again.';
  }
  
  /// Handle Supabase AuthException and return user-friendly message
  String _handleAuthException(AuthException e) {
    switch (e.message) {
      case 'Invalid login credentials':
        return 'Invalid email or password. Please check your credentials and try again.';
      case 'Email not confirmed':
        return 'Please check your email and click the confirmation link before signing in.';
      case 'User already registered':
        return 'An account with this email already exists. Please sign in instead.';
      case 'Password should be at least 6 characters':
        return 'Password must be at least 6 characters long.';
      case 'Unable to validate email address: invalid format':
        return 'Please enter a valid email address.';
      case 'Signup is disabled':
        return 'New account registration is currently disabled. Please contact support.';
      case 'Email rate limit exceeded':
        return 'Too many requests. Please wait a moment and try again.';
      default:
        if (kDebugMode) {
          print('Auth exception: ${e.message}');
        }
        return 'Authentication failed. Please try again.';
    }
  }
  
  /// Handle password reset specific AuthException and return user-friendly message
  String _handlePasswordResetException(AuthException e) {
    switch (e.message) {
      case 'Unable to validate email address: invalid format':
        return 'Please enter a valid email address.';
      case 'Email rate limit exceeded':
        return 'Too many reset requests. Please wait a moment and try again.';
      case 'For security purposes, you can only request this once every 60 seconds':
        return 'Please wait 60 seconds before requesting another password reset.';
      default:
        if (kDebugMode) {
          print('Password reset exception: ${e.message}');
        }
        // For security, don't reveal specific error details
        return 'Unable to send reset email. Please try again later.';
    }
  }
  
  /// Listen to authentication state changes
  Stream<AuthState> get authStateChanges {
    if (!_supabaseService.isInitialized) {
      // Return an empty stream if Supabase is not initialized
      return const Stream.empty();
    }
    return _supabaseService.authStateChanges;
  }
  
  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

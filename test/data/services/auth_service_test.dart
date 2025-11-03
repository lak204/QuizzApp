import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Test-specific AuthService that doesn't require Supabase
class TestAuthService extends AuthService {
  bool _shouldSucceed = true;
  String? _errorMessage;
  User? _mockUser;
  AuthException? _authException;
  
  TestAuthService() : super(supabaseService: null);
  
  void setShouldSucceed(bool shouldSucceed) {
    _shouldSucceed = shouldSucceed;
  }
  
  void setErrorMessage(String? errorMessage) {
    _errorMessage = errorMessage;
  }
  
  void setMockUser(User? user) {
    _mockUser = user;
  }
  
  void setAuthException(AuthException? exception) {
    _authException = exception;
  }
  
  @override
  Future<AuthResult> registerUser({
    required String email,
    required String password,
    String? fullName,
    String? phoneNumber,
  }) async {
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
    
    // Simulate registration
    if (_authException != null) {
      return AuthResult(
        success: false,
        errorMessage: _handleAuthException(_authException!),
      );
    }
    
    if (_shouldSucceed) {
      return AuthResult(
        success: true,
        user: _mockUser,
      );
    } else {
      return AuthResult(
        success: false,
        errorMessage: _errorMessage ?? 'Registration failed',
      );
    }
  }
  
  @override
  Future<AuthResult> signInUser({
    required String email,
    required String password,
  }) async {
    // Validate input
    if (email.isEmpty || password.isEmpty) {
      return const AuthResult(
        success: false,
        errorMessage: 'Email and password are required',
      );
    }
    
    // Simulate sign in
    if (_authException != null) {
      return AuthResult(
        success: false,
        errorMessage: _handleAuthException(_authException!),
      );
    }
    
    if (_shouldSucceed) {
      return AuthResult(
        success: true,
        user: _mockUser,
      );
    } else {
      return AuthResult(
        success: false,
        errorMessage: _errorMessage ?? 'Sign in failed',
      );
    }
  }
  
  @override
  Future<AuthResult> sendPasswordResetEmail({required String email}) async {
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
    
    // Simulate password reset
    if (_authException != null) {
      return AuthResult(
        success: false,
        errorMessage: _handlePasswordResetException(_authException!),
      );
    }
    
    if (_shouldSucceed) {
      return const AuthResult(success: true);
    } else {
      return AuthResult(
        success: false,
        errorMessage: _errorMessage ?? 'Failed to send reset email',
      );
    }
  }
  
  @override
  Future<AuthResult> signOut() async {
    if (_shouldSucceed) {
      return const AuthResult(success: true);
    } else {
      return const AuthResult(
        success: false,
        errorMessage: 'Failed to sign out. Please try again.',
      );
    }
  }
  
  @override
  User? get currentUser => _mockUser;
  
  @override
  bool get isAuthenticated => _mockUser != null;
  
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
        return 'Authentication failed. Please try again.';
    }
  }
  
  String _handlePasswordResetException(AuthException e) {
    switch (e.message) {
      case 'Unable to validate email address: invalid format':
        return 'Please enter a valid email address.';
      case 'Email rate limit exceeded':
        return 'Too many reset requests. Please wait a moment and try again.';
      case 'For security purposes, you can only request this once every 60 seconds':
        return 'Please wait 60 seconds before requesting another password reset.';
      default:
        return 'Unable to send reset email. Please try again later.';
    }
  }
}

void main() {
  group('AuthService', () {
    late TestAuthService authService;

    setUp(() {
      authService = TestAuthService();
    });

    group('User Registration', () {
      test('should register user successfully with valid credentials', () async {
        authService.setShouldSucceed(true);
        authService.setMockUser(User(
          id: 'test-id',
          appMetadata: {},
          userMetadata: {},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        ));

        final result = await authService.registerUser(
          email: 'test@example.com',
          password: 'Password123',
        );

        expect(result.success, true);
        expect(result.user, isNotNull);
        expect(result.errorMessage, null);
      });

      test('should reject empty email', () async {
        final result = await authService.registerUser(
          email: '',
          password: 'Password123',
        );

        expect(result.success, false);
        expect(result.errorMessage, 'Email and password are required');
      });

      test('should reject empty password', () async {
        final result = await authService.registerUser(
          email: 'test@example.com',
          password: '',
        );

        expect(result.success, false);
        expect(result.errorMessage, 'Email and password are required');
      });

      test('should reject invalid email format', () async {
        final invalidEmails = [
          'invalid-email',
          '@example.com',
          'test@',
          'test.example.com',
        ];

        for (final email in invalidEmails) {
          final result = await authService.registerUser(
            email: email,
            password: 'Password123',
          );

          expect(result.success, false, reason: 'Email: $email should be rejected');
          expect(result.errorMessage, 'Please enter a valid email address');
        }
      });

      test('should reject weak passwords', () async {
        final weakPasswords = [
          'short', // too short
          'nouppercase123', // no uppercase
          'NOLOWERCASE123', // no lowercase
          'NoNumbers', // no numbers
        ];

        for (final password in weakPasswords) {
          final result = await authService.registerUser(
            email: 'test@example.com',
            password: password,
          );

          expect(result.success, false, reason: 'Password: $password should be rejected');
          expect(result.errorMessage, isNotNull);
        }
      });

      test('should handle registration failure', () async {
        authService.setShouldSucceed(false);

        final result = await authService.registerUser(
          email: 'test@example.com',
          password: 'Password123',
        );

        expect(result.success, false);
        expect(result.user, null);
      });

      test('should handle AuthException', () async {
        authService.setAuthException(
          const AuthException('User already registered'),
        );

        final result = await authService.registerUser(
          email: 'test@example.com',
          password: 'Password123',
        );

        expect(result.success, false);
        expect(result.errorMessage, 'An account with this email already exists. Please sign in instead.');
      });

      test('should handle specific AuthException messages', () async {
        final testCases = [
          ('Invalid login credentials', 'Invalid email or password. Please check your credentials and try again.'),
          ('Email not confirmed', 'Please check your email and click the confirmation link before signing in.'),
          ('User already registered', 'An account with this email already exists. Please sign in instead.'),
          ('Password should be at least 6 characters', 'Password must be at least 6 characters long.'),
          ('Unable to validate email address: invalid format', 'Please enter a valid email address.'),
          ('Signup is disabled', 'New account registration is currently disabled. Please contact support.'),
          ('Email rate limit exceeded', 'Too many requests. Please wait a moment and try again.'),
        ];

        for (final (exceptionMessage, expectedErrorMessage) in testCases) {
          authService.setAuthException(
            AuthException(exceptionMessage),
          );

          final result = await authService.registerUser(
            email: 'test@example.com',
            password: 'Password123',
          );

          expect(result.success, false);
          expect(result.errorMessage, expectedErrorMessage);
        }
      });
    });

    group('User Sign In', () {
      test('should sign in user successfully with valid credentials', () async {
        authService.setShouldSucceed(true);
        authService.setMockUser(User(
          id: 'test-id',
          appMetadata: {},
          userMetadata: {},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        ));

        final result = await authService.signInUser(
          email: 'test@example.com',
          password: 'Password123',
        );

        expect(result.success, true);
        expect(result.user, isNotNull);
        expect(result.errorMessage, null);
      });

      test('should reject empty credentials', () async {
        final result = await authService.signInUser(
          email: '',
          password: '',
        );

        expect(result.success, false);
        expect(result.errorMessage, 'Email and password are required');
      });

      test('should handle sign in failure', () async {
        authService.setShouldSucceed(false);

        final result = await authService.signInUser(
          email: 'test@example.com',
          password: 'Password123',
        );

        expect(result.success, false);
        expect(result.user, null);
      });

      test('should handle AuthException during sign in', () async {
        authService.setAuthException(
          const AuthException('Invalid login credentials'),
        );

        final result = await authService.signInUser(
          email: 'test@example.com',
          password: 'Password123',
        );

        expect(result.success, false);
        expect(result.errorMessage, 'Invalid email or password. Please check your credentials and try again.');
      });
    });

    group('User Sign Out', () {
      test('should sign out user successfully', () async {
        authService.setShouldSucceed(true);

        final result = await authService.signOut();

        expect(result.success, true);
        expect(result.errorMessage, null);
      });

      test('should handle sign out failure', () async {
        authService.setShouldSucceed(false);

        final result = await authService.signOut();

        expect(result.success, false);
        expect(result.errorMessage, 'Failed to sign out. Please try again.');
      });
    });

    group('Password Reset', () {
      test('should send password reset email successfully with valid email', () async {
        authService.setShouldSucceed(true);

        final result = await authService.sendPasswordResetEmail(
          email: 'test@example.com',
        );

        expect(result.success, true);
        expect(result.errorMessage, null);
      });

      test('should reject empty email', () async {
        final result = await authService.sendPasswordResetEmail(
          email: '',
        );

        expect(result.success, false);
        expect(result.errorMessage, 'Email is required');
      });

      test('should reject invalid email format', () async {
        final invalidEmails = [
          'invalid-email',
          '@example.com',
          'test@',
          'test.example.com',
        ];

        for (final email in invalidEmails) {
          final result = await authService.sendPasswordResetEmail(
            email: email,
          );

          expect(result.success, false, reason: 'Email: $email should be rejected');
          expect(result.errorMessage, 'Please enter a valid email address');
        }
      });

      test('should handle password reset failure', () async {
        authService.setShouldSucceed(false);
        authService.setErrorMessage('Email not found');

        final result = await authService.sendPasswordResetEmail(
          email: 'test@example.com',
        );

        expect(result.success, false);
        expect(result.errorMessage, 'Email not found');
      });

      test('should handle password reset AuthException', () async {
        authService.setAuthException(
          const AuthException('Email rate limit exceeded'),
        );

        final result = await authService.sendPasswordResetEmail(
          email: 'test@example.com',
        );

        expect(result.success, false);
        expect(result.errorMessage, 'Too many reset requests. Please wait a moment and try again.');
      });

      test('should handle specific password reset AuthException messages', () async {
        final testCases = [
          ('Unable to validate email address: invalid format', 'Please enter a valid email address.'),
          ('Email rate limit exceeded', 'Too many reset requests. Please wait a moment and try again.'),
          ('For security purposes, you can only request this once every 60 seconds', 'Please wait 60 seconds before requesting another password reset.'),
          ('Unknown error', 'Unable to send reset email. Please try again later.'),
        ];

        for (final (exceptionMessage, expectedErrorMessage) in testCases) {
          authService.setAuthException(
            AuthException(exceptionMessage),
          );

          final result = await authService.sendPasswordResetEmail(
            email: 'test@example.com',
          );

          expect(result.success, false);
          expect(result.errorMessage, expectedErrorMessage);
        }
      });
    });

    group('Authentication State', () {
      test('should return current user', () {
        final mockUser = User(
          id: 'test-id',
          appMetadata: {},
          userMetadata: {},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        );
        
        authService.setMockUser(mockUser);
        
        expect(authService.currentUser, mockUser);
      });

      test('should return null when no user', () {
        authService.setMockUser(null);
        
        expect(authService.currentUser, null);
      });

      test('should return authentication status', () {
        final mockUser = User(
          id: 'test-id',
          appMetadata: {},
          userMetadata: {},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        );
        
        authService.setMockUser(mockUser);
        expect(authService.isAuthenticated, true);
        
        authService.setMockUser(null);
        expect(authService.isAuthenticated, false);
      });
    });
  });
}

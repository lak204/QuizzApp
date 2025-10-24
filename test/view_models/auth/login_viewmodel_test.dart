import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/view_models/auth/login_viewmodel.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

/// Mock AuthService for testing
class MockAuthService extends AuthService {
  bool _shouldSucceed = true;
  String? _errorMessage;
  
  void setShouldSucceed(bool shouldSucceed) {
    _shouldSucceed = shouldSucceed;
  }
  
  void setErrorMessage(String? errorMessage) {
    _errorMessage = errorMessage;
  }
  
  @override
  Future<AuthResult> signInUser({
    required String email,
    required String password,
  }) async {
    if (_shouldSucceed) {
      return const AuthResult(success: true);
    } else {
      return AuthResult(
        success: false,
        errorMessage: _errorMessage ?? 'Sign in failed',
      );
    }
  }
}

void main() {
  group('LoginViewModel', () {
    late LoginViewModel viewModel;
    late MockAuthService mockAuthService;

    setUp(() {
      mockAuthService = MockAuthService();
      viewModel = LoginViewModel(authService: mockAuthService);
    });

    tearDown(() {
      viewModel.dispose();
    });

    group('Email Validation', () {
      test('should validate correct email format', () {
        viewModel.updateEmail('test@example.com');
        expect(viewModel.isEmailValid, true);
        expect(viewModel.getEmailError(), null);
      });

      test('should reject invalid email formats', () {
        final invalidEmails = [
          'invalid-email',
          '@example.com',
          'test@',
          'test.example.com',
          '',
        ];

        for (final email in invalidEmails) {
          viewModel.updateEmail(email);
          expect(viewModel.isEmailValid, false, reason: 'Email: $email should be invalid');
          expect(viewModel.getEmailError(), isNotNull, reason: 'Email: $email should have error');
        }
      });

      test('should trim whitespace from email', () {
        viewModel.updateEmail('  test@example.com  ');
        expect(viewModel.email, 'test@example.com');
        expect(viewModel.isEmailValid, true);
      });
    });

    group('Password Validation', () {
      test('should validate non-empty password', () {
        viewModel.updatePassword('anypassword');
        expect(viewModel.isPasswordValid, true);
        expect(viewModel.getPasswordError(), null);
      });

      test('should reject empty password', () {
        viewModel.updatePassword('');
        expect(viewModel.isPasswordValid, false);
        expect(viewModel.getPasswordError(), 'Please enter your password');
      });
    });

    group('Form Validation', () {
      test('should be valid when both fields are correct', () {
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('password123');
        expect(viewModel.isFormValid, true);
      });

      test('should be invalid when email is incorrect', () {
        viewModel.updateEmail('invalid-email');
        viewModel.updatePassword('password123');
        expect(viewModel.isFormValid, false);
      });

      test('should be invalid when password is empty', () {
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('');
        expect(viewModel.isFormValid, false);
      });
    });

    group('Sign In Process', () {
      test('should sign in user successfully', () async {
        mockAuthService.setShouldSucceed(true);
        
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('password123');

        final result = await viewModel.signInUser();
        
        expect(result, true);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
      });

      test('should handle sign in failure', () async {
        mockAuthService.setShouldSucceed(false);
        mockAuthService.setErrorMessage('Invalid credentials');
        
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('wrongpassword');

        final result = await viewModel.signInUser();
        
        expect(result, false);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, 'Invalid credentials');
      });

      test('should not sign in with invalid form', () async {
        viewModel.updateEmail('invalid-email');
        viewModel.updatePassword('');

        final result = await viewModel.signInUser();
        
        expect(result, false);
        expect(viewModel.errorMessage, 'Please fill in all fields correctly');
      });

      test('should show loading state during sign in', () async {
        mockAuthService.setShouldSucceed(true);
        
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('password123');

        // Start sign in
        final signInFuture = viewModel.signInUser();
        
        // Check loading state
        expect(viewModel.isLoading, true);
        
        // Wait for completion
        await signInFuture;
        
        expect(viewModel.isLoading, false);
      });
    });

    group('Error Handling', () {
      test('should clear error when fields are updated', () async {
        // Set an error first
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('password123');
        
        // Simulate sign in failure
        mockAuthService.setShouldSucceed(false);
        mockAuthService.setErrorMessage('Test error');
        await viewModel.signInUser();
        
        expect(viewModel.errorMessage, 'Test error');
        
        // Update a field should clear the error
        viewModel.updateEmail('new@example.com');
        expect(viewModel.errorMessage, null);
      });
    });

    group('Form Reset', () {
      test('should reset all form fields and states', () {
        // Set some values
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('password123');
        
        // Reset form
        viewModel.resetForm();
        
        expect(viewModel.email, '');
        expect(viewModel.password, '');
        expect(viewModel.isEmailValid, false);
        expect(viewModel.isPasswordValid, false);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
      });
    });
  });
}

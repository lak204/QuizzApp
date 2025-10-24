import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/view_models/auth/forgot_password_viewmodel.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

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
  Future<AuthResult> sendPasswordResetEmail({required String email}) async {
    if (_shouldSucceed) {
      return const AuthResult(success: true);
    } else {
      return AuthResult(
        success: false,
        errorMessage: _errorMessage ?? 'Test error message',
      );
    }
  }
}

void main() {
  group('ForgotPasswordViewModel', () {
    late ForgotPasswordViewModel viewModel;
    late MockAuthService mockAuthService;

    setUp(() {
      mockAuthService = MockAuthService();
      viewModel = ForgotPasswordViewModel(authService: mockAuthService);
    });

    tearDown(() {
      viewModel.dispose();
    });

    group('Email validation', () {
      test('should validate correct email format', () {
        viewModel.updateEmail('test@example.com');
        expect(viewModel.isEmailValid, true);
        expect(viewModel.getEmailError(), null);
      });

      test('should reject invalid email format', () {
        viewModel.updateEmail('invalid-email');
        expect(viewModel.isEmailValid, false);
        expect(viewModel.getEmailError(), 'Please enter a valid email address');
      });

      test('should reject empty email', () {
        viewModel.updateEmail('');
        expect(viewModel.isEmailValid, false);
        expect(viewModel.getEmailError(), 'Please enter your email');
      });

      test('should reject email with spaces', () {
        viewModel.updateEmail('  test@example.com  ');
        expect(viewModel.email, 'test@example.com'); // Should be trimmed
        expect(viewModel.isEmailValid, true);
      });

      test('should validate various email formats', () {
        final validEmails = [
          'user@example.com',
          'user.name@example.com',
          'user+tag@example.co.uk',
          'user123@example-domain.com',
        ];

        for (final email in validEmails) {
          viewModel.updateEmail(email);
          expect(viewModel.isEmailValid, true, reason: 'Email $email should be valid');
        }
      });

      test('should reject various invalid email formats', () {
        final invalidEmails = [
          'user@',
          '@example.com',
          'user.example.com',
          'user@.com',
          'user@example.',
          'user name@example.com',
        ];

        for (final email in invalidEmails) {
          viewModel.updateEmail(email);
          expect(viewModel.isEmailValid, false, reason: 'Email $email should be invalid');
        }
      });
    });

    group('Form validation', () {
      test('should be valid when email is valid', () {
        viewModel.updateEmail('test@example.com');
        expect(viewModel.isFormValid, true);
      });

      test('should be invalid when email is invalid', () {
        viewModel.updateEmail('invalid-email');
        expect(viewModel.isFormValid, false);
      });

      test('should be invalid when email is empty', () {
        viewModel.updateEmail('');
        expect(viewModel.isFormValid, false);
      });
    });

    group('State management', () {
      test('should initialize with correct default values', () {
        expect(viewModel.email, '');
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
        expect(viewModel.isSuccess, false);
        expect(viewModel.successMessage, null);
        expect(viewModel.isEmailValid, false);
        expect(viewModel.isFormValid, false);
      });

      test('should clear error when email is updated', () {
        // First set an error
        viewModel.updateEmail('invalid');
        viewModel.sendResetEmail();
        
        // Then update email - should clear error
        viewModel.updateEmail('test@example.com');
        expect(viewModel.errorMessage, null);
      });

      test('should clear success when email is updated', () {
        // First set success
        viewModel.updateEmail('test@example.com');
        viewModel.sendResetEmail();
        
        // Then update email - should clear success
        viewModel.updateEmail('new@example.com');
        expect(viewModel.isSuccess, false);
        expect(viewModel.successMessage, null);
      });
    });

    group('Password reset email sending', () {
      test('should send reset email successfully', () async {
        viewModel.updateEmail('test@example.com');
        mockAuthService.setShouldSucceed(true);

        final result = await viewModel.sendResetEmail();

        expect(result, true);
        expect(viewModel.isSuccess, true);
        expect(viewModel.successMessage, isNotNull);
        expect(viewModel.errorMessage, null);
        expect(viewModel.isLoading, false);
      });

      test('should handle reset email failure', () async {
        viewModel.updateEmail('test@example.com');
        mockAuthService.setShouldSucceed(false);
        mockAuthService.setErrorMessage('Email not found');

        final result = await viewModel.sendResetEmail();

        expect(result, false);
        expect(viewModel.isSuccess, false);
        expect(viewModel.errorMessage, 'Email not found');
        expect(viewModel.isLoading, false);
      });

      test('should show loading state during reset request', () async {
        viewModel.updateEmail('test@example.com');
        mockAuthService.setShouldSucceed(true);

        // Start the reset process
        final future = viewModel.sendResetEmail();
        
        // Check loading state
        expect(viewModel.isLoading, true);
        
        // Wait for completion
        await future;
        
        // Check loading state is cleared
        expect(viewModel.isLoading, false);
      });

      test('should not send reset email with invalid form', () async {
        viewModel.updateEmail('invalid-email');

        final result = await viewModel.sendResetEmail();

        expect(result, false);
        expect(viewModel.errorMessage, 'Please enter a valid email address');
        expect(viewModel.isLoading, false);
      });

      test('should not send reset email with empty email', () async {
        viewModel.updateEmail('');

        final result = await viewModel.sendResetEmail();

        expect(result, false);
        expect(viewModel.errorMessage, 'Please enter a valid email address');
        expect(viewModel.isLoading, false);
      });
    });

    group('Form reset', () {
      test('should reset all form data', () {
        // Set some data
        viewModel.updateEmail('test@example.com');
        viewModel.sendResetEmail();

        // Reset form
        viewModel.resetForm();

        expect(viewModel.email, '');
        expect(viewModel.isEmailValid, false);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
        expect(viewModel.isSuccess, false);
        expect(viewModel.successMessage, null);
      });
    });

    group('Error handling', () {
      test('should handle network errors gracefully', () async {
        viewModel.updateEmail('test@example.com');
        mockAuthService.setShouldSucceed(false);
        mockAuthService.setErrorMessage(null); // Simulate network error

        final result = await viewModel.sendResetEmail();

        expect(result, false);
        expect(viewModel.errorMessage, 'Test error message');
        expect(viewModel.isLoading, false);
      });
    });
  });
}

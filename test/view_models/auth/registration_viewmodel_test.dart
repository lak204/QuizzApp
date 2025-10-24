import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/view_models/auth/registration_viewmodel.dart';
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
  Future<AuthResult> registerUser({
    required String email,
    required String password,
    String? fullName,
    String? phoneNumber,
  }) async {
    if (_shouldSucceed) {
      return const AuthResult(success: true);
    } else {
      return AuthResult(
        success: false,
        errorMessage: _errorMessage ?? 'Registration failed',
      );
    }
  }
}

void main() {
  group('RegistrationViewModel', () {
    late RegistrationViewModel viewModel;
    late MockAuthService mockAuthService;

    setUp(() {
      mockAuthService = MockAuthService();
      viewModel = RegistrationViewModel(authService: mockAuthService);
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
      test('should validate strong password', () {
        viewModel.updatePassword('Password123');
        expect(viewModel.isPasswordValid, true);
        expect(viewModel.getPasswordError(), null);
      });

      test('should reject weak passwords', () {
        final weakPasswords = [
          'password', // no uppercase, no number
          'PASSWORD', // no lowercase, no number
          'Password', // no number
          'password123', // no uppercase
          'PASSWORD123', // no lowercase
          'Pass1', // too short
          '', // empty
        ];

        for (final password in weakPasswords) {
          viewModel.updatePassword(password);
          expect(viewModel.isPasswordValid, false, reason: 'Password: $password should be invalid');
          expect(viewModel.getPasswordError(), isNotNull, reason: 'Password: $password should have error');
        }
      });

      test('should accept valid passwords with different patterns', () {
        final validPasswords = [
          'Password123',
          'MySecure1',
          'Test1234',
          'Abc12345',
        ];

        for (final password in validPasswords) {
          viewModel.updatePassword(password);
          expect(viewModel.isPasswordValid, true, reason: 'Password: $password should be valid');
          expect(viewModel.getPasswordError(), null, reason: 'Password: $password should not have error');
        }
      });
    });

    group('Confirm Password Validation', () {
      test('should validate matching passwords', () {
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Password123');
        expect(viewModel.isConfirmPasswordValid, true);
        expect(viewModel.getConfirmPasswordError(), null);
      });

      test('should reject non-matching passwords', () {
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Different123');
        expect(viewModel.isConfirmPasswordValid, false);
        expect(viewModel.getConfirmPasswordError(), 'Passwords do not match');
      });

      test('should handle empty confirm password', () {
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('');
        expect(viewModel.isConfirmPasswordValid, false);
        expect(viewModel.getConfirmPasswordError(), 'Please confirm your password');
      });
    });

    group('Form Validation', () {
      test('should be valid when all fields are correct', () {
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Password123');
        expect(viewModel.isFormValid, true);
      });

      test('should be invalid when any field is incorrect', () {
        // Invalid email
        viewModel.updateEmail('invalid-email');
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Password123');
        expect(viewModel.isFormValid, false);

        // Valid email, invalid password
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('weak');
        expect(viewModel.isFormValid, false);

        // Valid email and password, invalid confirm password
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Different123');
        expect(viewModel.isFormValid, false);
      });
    });

    group('Registration Process', () {
      test('should register user successfully', () async {
        mockAuthService.setShouldSucceed(true);
        
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Password123');

        final result = await viewModel.registerUser();
        
        expect(result, true);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
      });

      test('should handle registration failure', () async {
        mockAuthService.setShouldSucceed(false);
        mockAuthService.setErrorMessage('Email already exists');
        
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Password123');

        final result = await viewModel.registerUser();
        
        expect(result, false);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, 'Email already exists');
      });

      test('should not register with invalid form', () async {
        viewModel.updateEmail('invalid-email');
        viewModel.updatePassword('weak');
        viewModel.updateConfirmPassword('different');

        final result = await viewModel.registerUser();
        
        expect(result, false);
        expect(viewModel.errorMessage, 'Please fill in all fields correctly');
      });

      test('should show loading state during registration', () async {
        mockAuthService.setShouldSucceed(true);
        
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Password123');

        // Start registration
        final registrationFuture = viewModel.registerUser();
        
        // Check loading state
        expect(viewModel.isLoading, true);
        
        // Wait for completion
        await registrationFuture;
        
        expect(viewModel.isLoading, false);
      });
    });

    group('Error Handling', () {
      test('should clear error when fields are updated', () async {
        // Set an error first
        viewModel.updateEmail('test@example.com');
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Password123');
        
        // Simulate registration failure
        mockAuthService.setShouldSucceed(false);
        mockAuthService.setErrorMessage('Test error');
        await viewModel.registerUser();
        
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
        viewModel.updatePassword('Password123');
        viewModel.updateConfirmPassword('Password123');
        
        // Reset form
        viewModel.resetForm();
        
        expect(viewModel.email, '');
        expect(viewModel.password, '');
        expect(viewModel.confirmPassword, '');
        expect(viewModel.isEmailValid, false);
        expect(viewModel.isPasswordValid, false);
        expect(viewModel.isConfirmPasswordValid, false);
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
      });
    });
  });
}

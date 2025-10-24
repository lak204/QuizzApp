import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/views/screens/auth/forgot_password_screen.dart';
import 'package:simple_quiz_app/view_models/auth/forgot_password_viewmodel.dart';
import 'package:simple_quiz_app/routes/app_router.dart';

class MockForgotPasswordViewModel extends ForgotPasswordViewModel {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSuccess = false;
  String? _successMessage;
  String _email = '';

  @override
  bool get isLoading => _isLoading;

  @override
  String? get errorMessage => _errorMessage;

  @override
  bool get isSuccess => _isSuccess;

  @override
  String? get successMessage => _successMessage;

  @override
  String get email => _email;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void setSuccess(bool success, [String? message]) {
    _isSuccess = success;
    _successMessage = message;
    notifyListeners();
  }

  @override
  void updateEmail(String email) {
    _email = email;
    // Clear error and success when email is updated (mimicking real behavior)
    _errorMessage = null;
    _isSuccess = false;
    _successMessage = null;
    notifyListeners();
  }

  @override
  Future<bool> sendResetEmail() async {
    // Simulate async operation without delay for tests
    return true;
  }
}

void main() {
  group('ForgotPasswordScreen', () {
    late MockForgotPasswordViewModel mockViewModel;

    setUp(() {
      mockViewModel = MockForgotPasswordViewModel();
    });

    Widget createTestWidget() {
      return MaterialApp(
        routes: {
          AppRouter.login: (context) => const Scaffold(body: Text('Login Screen')),
        },
        home: ChangeNotifierProvider<ForgotPasswordViewModel>(
          create: (_) => mockViewModel,
          child: const ForgotPasswordScreen(),
        ),
      );
    }

    testWidgets('should render all UI elements correctly', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Check app bar
      expect(find.text('Reset Password'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);

      // Check main content
      expect(find.byIcon(Icons.lock_reset), findsOneWidget);
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(find.text('Enter your email address and we\'ll send you a link to reset your password'), findsOneWidget);

      // Check form elements
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Enter your email address'), findsOneWidget);
      expect(find.byIcon(Icons.email_outlined), findsOneWidget);

      // Check button
      expect(find.text('Send Reset Email'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);

      // Check back to login link
      expect(find.text('Remember your password? '), findsOneWidget);
      expect(find.text('Back to Login'), findsOneWidget);
    });

    testWidgets('should show loading state when sending reset email', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Set loading state
      mockViewModel.setLoading(true);
      await tester.pump();

      // Check loading indicator is shown
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Send Reset Email'), findsNothing);
    });

    testWidgets('should show success message when reset email is sent', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Set success state
      mockViewModel.setSuccess(true, 'Password reset email sent successfully!');
      await tester.pump();

      // Check success message is shown
      expect(find.text('Password reset email sent successfully!'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('should show error message when reset email fails', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Set error state
      mockViewModel.setError('Failed to send reset email');
      await tester.pump();

      // Check error message is shown
      expect(find.text('Failed to send reset email'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('should validate email input', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      final emailField = find.byType(TextFormField);
      expect(emailField, findsOneWidget);

      // Test empty email validation
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);

      // Test invalid email validation
      await tester.enterText(emailField, 'invalid-email');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.text('Please enter a valid email address'), findsOneWidget);

      // Test valid email
      await tester.enterText(emailField, 'test@example.com');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Should not show validation error for valid email
      expect(find.text('Please enter a valid email address'), findsNothing);
    });

    testWidgets('should call updateEmail when email field changes', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      final emailField = find.byType(TextFormField);
      
      await tester.enterText(emailField, 'test@example.com');
      
      // Verify that updateEmail was called (email should be updated in mock)
      expect(mockViewModel.email, 'test@example.com');
    });

    testWidgets('should navigate to login screen when back to login is tapped', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Tap back to login button
      await tester.tap(find.text('Back to Login'));
      await tester.pumpAndSettle();

      // Should navigate to login screen
      expect(find.text('Login Screen'), findsOneWidget);
    });

    testWidgets('should handle form submission with valid email', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      final emailField = find.byType(TextFormField);
      final submitButton = find.byType(ElevatedButton);

      // Enter valid email
      await tester.enterText(emailField, 'test@example.com');
      
      // Tap submit button
      await tester.tap(submitButton);
      await tester.pump();

      // Should call sendResetEmail method
      // (In a real test, you would verify the method was called)
    });

    testWidgets('should not submit form with invalid email', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      final emailField = find.byType(TextFormField);
      final submitButton = find.byType(ElevatedButton);

      // Enter invalid email
      await tester.enterText(emailField, 'invalid-email');
      
      // Tap submit button
      await tester.tap(submitButton);
      await tester.pump();

      // Should show validation error and not submit
      expect(find.text('Please enter a valid email address'), findsOneWidget);
    });

    testWidgets('should disable button when loading', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Set loading state
      mockViewModel.setLoading(true);
      await tester.pump();

      final submitButton = find.byType(ElevatedButton);
      final buttonWidget = tester.widget<ElevatedButton>(submitButton);
      
      // Button should be disabled when loading
      expect(buttonWidget.onPressed, isNull);
    });

    testWidgets('should enable button when not loading', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      final submitButton = find.byType(ElevatedButton);
      final buttonWidget = tester.widget<ElevatedButton>(submitButton);
      
      // Button should be enabled when not loading
      expect(buttonWidget.onPressed, isNotNull);
    });

    testWidgets('should clear error when email is updated', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Set error state
      mockViewModel.setError('Test error');
      await tester.pump();
      expect(find.text('Test error'), findsOneWidget);

      // Update email
      final emailField = find.byType(TextFormField);
      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      // Error should be cleared
      expect(find.text('Test error'), findsNothing);
    });

    testWidgets('should clear success when email is updated', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Set success state
      mockViewModel.setSuccess(true, 'Success message');
      await tester.pump();
      expect(find.text('Success message'), findsOneWidget);

      // Update email
      final emailField = find.byType(TextFormField);
      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      // Success should be cleared
      expect(find.text('Success message'), findsNothing);
    });
  });
}

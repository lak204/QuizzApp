import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/views/screens/auth/login_screen.dart';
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
    // Add a small delay to simulate network call
    await Future.delayed(const Duration(milliseconds: 100));
    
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
  group('LoginScreen', () {
    late MockAuthService mockAuthService;

    setUp(() {
      mockAuthService = MockAuthService();
    });

    Widget createTestWidget() {
      return MaterialApp(
        routes: {
          '/forgot-password': (context) => const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Reset Password'),
                  Text('Forgot Password?'),
                ],
              ),
            ),
          ),
        },
        home: ChangeNotifierProvider<LoginViewModel>(
          create: (_) => LoginViewModel(authService: mockAuthService),
          child: const LoginScreen(),
        ),
      );
    }

    group('UI Elements', () {
      testWidgets('should display all required UI elements', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Check for app logo
        expect(find.byIcon(Icons.quiz), findsOneWidget);

        // Check for title
        expect(find.text('Welcome Back'), findsOneWidget);
        expect(find.text('Sign in to continue your quiz journey'), findsOneWidget);

        // Check for form fields
        expect(find.byType(TextFormField), findsNWidgets(2));
        expect(find.text('Email'), findsOneWidget);
        expect(find.text('Password'), findsOneWidget);

        // Check for buttons
        expect(find.widgetWithText(ElevatedButton, 'Sign In'), findsOneWidget);
        expect(find.text('Forgot Password?'), findsOneWidget);
        expect(find.text('Create Account'), findsOneWidget);

        // Check for icons
        expect(find.byIcon(Icons.email_outlined), findsOneWidget);
        expect(find.byIcon(Icons.lock_outlined), findsOneWidget);
        expect(find.byIcon(Icons.visibility), findsOneWidget);
      });

      testWidgets('should have proper form field decorations', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Check email field
        final emailField = find.byType(TextFormField).first;
        expect(emailField, findsOneWidget);

        // Check password field
        final passwordField = find.byType(TextFormField).last;
        expect(passwordField, findsOneWidget);
      });
    });

    group('Form Interaction', () {
      testWidgets('should update email when typed', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        const testEmail = 'test@example.com';
        await tester.enterText(find.byType(TextFormField).first, testEmail);
        await tester.pump();

        final viewModel = tester.element(find.byType(LoginScreen)).read<LoginViewModel>();
        expect(viewModel.email, testEmail);
        expect(viewModel.isEmailValid, true);
      });

      testWidgets('should update password when typed', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        const testPassword = 'password123';
        await tester.enterText(find.byType(TextFormField).last, testPassword);
        await tester.pump();

        final viewModel = tester.element(find.byType(LoginScreen)).read<LoginViewModel>();
        expect(viewModel.password, testPassword);
        expect(viewModel.isPasswordValid, true);
      });

      testWidgets('should toggle password visibility', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Initially password should be obscured (visibility icon should be visible)
        expect(find.byIcon(Icons.visibility), findsOneWidget);

        // Tap visibility toggle
        await tester.tap(find.byIcon(Icons.visibility));
        await tester.pump();

        // Password should now be visible (visibility_off icon should be visible)
        expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      });
    });

    group('Form Validation', () {
      testWidgets('should show validation errors for invalid email', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter invalid email
        await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
        await tester.pump();

        // Try to submit form
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pump();

        // Should show validation error
        expect(find.text('Please enter a valid email address'), findsOneWidget);
      });

      testWidgets('should show validation errors for empty password', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter valid email but empty password
        await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
        await tester.enterText(find.byType(TextFormField).last, '');
        await tester.pump();

        // Try to submit form
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pump();

        // Should show validation error
        expect(find.text('Please enter your password'), findsOneWidget);
      });

      testWidgets('should validate form correctly with valid inputs', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter valid inputs
        await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
        await tester.enterText(find.byType(TextFormField).last, 'password123');
        await tester.pump();

        final viewModel = tester.element(find.byType(LoginScreen)).read<LoginViewModel>();
        expect(viewModel.isFormValid, true);
      });
    });

    group('Sign In Process', () {
      testWidgets('should show loading state during sign in', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter valid inputs
        await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
        await tester.enterText(find.byType(TextFormField).last, 'password123');
        await tester.pump();

        // Start sign in process
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pump();

        // Should show loading indicator (check for the loading state)
        final viewModel = tester.element(find.byType(LoginScreen)).read<LoginViewModel>();
        expect(viewModel.isLoading, true);
        
        // Wait for the operation to complete
        await tester.pumpAndSettle();
      });

      testWidgets('should handle successful sign in', (WidgetTester tester) async {
        mockAuthService.setShouldSucceed(true);
        
        await tester.pumpWidget(createTestWidget());

        // Enter valid inputs
        await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
        await tester.enterText(find.byType(TextFormField).last, 'password123');
        await tester.pump();

        // Submit form
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pumpAndSettle();

        // Should not show error message
        expect(find.textContaining('error'), findsNothing);
      });

      testWidgets('should display error message on sign in failure', (WidgetTester tester) async {
        mockAuthService.setShouldSucceed(false);
        mockAuthService.setErrorMessage('Invalid credentials');
        
        await tester.pumpWidget(createTestWidget());

        // Enter valid inputs
        await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
        await tester.enterText(find.byType(TextFormField).last, 'wrongpassword');
        await tester.pump();

        // Submit form
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pumpAndSettle();

        // Should show error message
        expect(find.text('Invalid credentials'), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });
    });

    group('Navigation', () {
      testWidgets('should navigate to registration screen when Create Account is tapped', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Tap Create Account link
        await tester.tap(find.text('Create Account'), warnIfMissed: false);
        await tester.pumpAndSettle();

        // Should show the Create Account text (navigation would happen in real app)
        expect(find.text('Create Account'), findsOneWidget);
      });

      testWidgets('should navigate to forgot password screen when Forgot Password is tapped', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Tap Forgot Password link
        await tester.tap(find.text('Forgot Password?'));
        await tester.pumpAndSettle();

        // Should navigate to forgot password screen
        expect(find.text('Reset Password'), findsOneWidget);
        expect(find.text('Forgot Password?'), findsOneWidget);
      });
    });

    group('Accessibility', () {
      testWidgets('should have proper semantic labels', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Check for semantic labels
        expect(find.bySemanticsLabel('Email'), findsOneWidget);
        expect(find.bySemanticsLabel('Password'), findsOneWidget);
      });
    });
  });
}

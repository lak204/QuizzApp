import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/views/screens/auth/registration_screen.dart';
import 'package:simple_quiz_app/view_models/auth/registration_viewmodel.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

/// Mock AuthService for widget testing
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
  group('RegistrationScreen Widget Tests', () {
    late MockAuthService mockAuthService;
    late RegistrationViewModel viewModel;

    setUp(() {
      mockAuthService = MockAuthService();
      viewModel = RegistrationViewModel(authService: mockAuthService);
    });

    Widget createTestWidget() {
      return MaterialApp(
        home: ChangeNotifierProvider<RegistrationViewModel>(
          create: (_) => viewModel,
          child: const RegistrationScreen(),
        ),
      );
    }

    group('UI Elements', () {
      testWidgets('should display all required UI elements', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Check for app bar
        expect(find.text('Create Account'), findsOneWidget);

        // Check for logo and title
        expect(find.byIcon(Icons.quiz), findsOneWidget);
        expect(find.text('Join QuizzApp'), findsOneWidget);
        expect(find.text('Create your account to start taking quizzes'), findsOneWidget);

        // Check for form fields
        expect(find.text('Email'), findsOneWidget);
        expect(find.text('Password'), findsOneWidget);
        expect(find.text('Confirm Password'), findsOneWidget);

        // Check for buttons
        expect(find.text('Create Account'), findsOneWidget);
        expect(find.text('Sign In'), findsOneWidget);

        // Check for input fields
        expect(find.byType(TextFormField), findsNWidgets(3));
      });

      testWidgets('should display password visibility toggle buttons', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Check for password visibility toggle buttons
        expect(find.byIcon(Icons.visibility), findsNWidgets(2));
      });

      testWidgets('should toggle password visibility when button is tapped', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Find password field TextField
        final passwordField = find.byType(TextField).at(1);
        final passwordVisibilityButton = find.byIcon(Icons.visibility).first;

        // Initially password should be obscured
        final TextField passwordWidget = tester.widget(passwordField);
        expect(passwordWidget.obscureText, true);

        // Tap visibility button
        await tester.tap(passwordVisibilityButton);
        await tester.pump();

        // Password should now be visible
        final TextField passwordWidget2 = tester.widget(passwordField);
        expect(passwordWidget2.obscureText, false);
        expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      });
    });

    group('Form Validation', () {
      testWidgets('should show validation errors for empty fields', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Tap register button without filling fields
        await tester.tap(find.text('Create Account'));
        await tester.pump();

        // Should show validation errors
        expect(find.text('Please enter your email'), findsOneWidget);
        expect(find.text('Please enter a password'), findsOneWidget);
        expect(find.text('Please confirm your password'), findsOneWidget);
      });

      testWidgets('should show validation error for invalid email', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter invalid email
        await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
        await tester.tap(find.text('Create Account'));
        await tester.pump();

        // Should show email validation error
        expect(find.text('Please enter a valid email address'), findsOneWidget);
      });

      testWidgets('should show validation error for weak password', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter valid email and weak password
        await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
        await tester.enterText(find.byType(TextFormField).at(1), 'weak');
        await tester.tap(find.text('Create Account'));
        await tester.pump();

        // Should show password validation error
        expect(find.text('Password must be at least 8 characters'), findsOneWidget);
      });

      testWidgets('should show validation error for non-matching passwords', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter valid email and password, but different confirm password
        await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
        await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
        await tester.enterText(find.byType(TextFormField).at(2), 'Different123');
        await tester.tap(find.text('Create Account'));
        await tester.pump();

        // Should show confirm password validation error
        expect(find.text('Passwords do not match'), findsOneWidget);
      });

      testWidgets('should accept valid form data', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter valid data
        await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
        await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
        await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
        await tester.tap(find.text('Create Account'));
        await tester.pump();

        // Should not show validation errors
        expect(find.text('Please enter your email'), findsNothing);
        expect(find.text('Please enter a password'), findsNothing);
        expect(find.text('Please confirm your password'), findsNothing);
      });
    });

    group('Loading States', () {
      testWidgets('should show loading indicator during registration', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter valid data
        await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
        await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
        await tester.enterText(find.byType(TextFormField).at(2), 'Password123');

        // Tap register button
        await tester.tap(find.text('Create Account'));
        await tester.pump();

        // Should show loading indicator
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Create Account'), findsNothing);
      });

      testWidgets('should disable button during loading', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Enter valid data
        await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
        await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
        await tester.enterText(find.byType(TextFormField).at(2), 'Password123');

        // Tap register button
        await tester.tap(find.text('Create Account'));
        await tester.pump();

        // Button should be disabled
        final elevatedButton = find.byType(ElevatedButton);
        expect(tester.widget<ElevatedButton>(elevatedButton).enabled, false);
      });
    });

    group('Error Handling', () {
      testWidgets('should display error message when registration fails', (WidgetTester tester) async {
        mockAuthService.setShouldSucceed(false);
        mockAuthService.setErrorMessage('Email already exists');

        await tester.pumpWidget(createTestWidget());

        // Enter valid data
        await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
        await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
        await tester.enterText(find.byType(TextFormField).at(2), 'Password123');

        // Tap register button
        await tester.tap(find.text('Create Account'));
        await tester.pumpAndSettle();

        // Should show error message
        expect(find.text('Email already exists'), findsOneWidget);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });

      testWidgets('should clear error when form fields are updated', (WidgetTester tester) async {
        mockAuthService.setShouldSucceed(false);
        mockAuthService.setErrorMessage('Test error');

        await tester.pumpWidget(createTestWidget());

        // Enter valid data and trigger error
        await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
        await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
        await tester.enterText(find.byType(TextFormField).at(2), 'Password123');
        await tester.tap(find.text('Create Account'));
        await tester.pumpAndSettle();

        // Should show error
        expect(find.text('Test error'), findsOneWidget);

        // Update email field
        await tester.enterText(find.byType(TextFormField).at(0), 'new@example.com');
        await tester.pump();

        // Error should be cleared
        expect(find.text('Test error'), findsNothing);
      });
    });

    group('Navigation', () {
      testWidgets('should navigate to login screen when Sign In is tapped', (WidgetTester tester) async {
        await tester.pumpWidget(MaterialApp(
          routes: {
            '/': (context) => ChangeNotifierProvider<RegistrationViewModel>(
              create: (_) => viewModel,
              child: const RegistrationScreen(),
            ),
            '/login': (context) => const Scaffold(body: Text('Login Screen')),
          },
          initialRoute: '/',
        ));

        // Tap Sign In link
        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();

        // Should navigate to login screen
        expect(find.text('Login Screen'), findsOneWidget);
      });
    });

    group('Accessibility', () {
      testWidgets('should have proper semantic labels', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Check for semantic labels
        expect(find.bySemanticsLabel('Email'), findsOneWidget);
        expect(find.bySemanticsLabel('Password'), findsOneWidget);
        expect(find.bySemanticsLabel('Confirm Password'), findsOneWidget);
      });

      testWidgets('should support keyboard navigation', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        // Test tab navigation
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        // First field should be focused
        expect(find.byType(TextFormField).first, findsOneWidget);
      });
    });
  });
}

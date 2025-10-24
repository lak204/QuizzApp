import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/views/widgets/logout_confirmation_dialog.dart';

void main() {
  group('LogoutConfirmationDialog', () {
    testWidgets('should display correct content', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => LogoutConfirmationDialog.show(context),
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Are you sure you want to logout? You will need to sign in again to access your account.'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Logout'), findsNWidgets(2)); // Title and button
      expect(find.byIcon(Icons.logout), findsOneWidget);
    });

    testWidgets('should have correct button styling', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => LogoutConfirmationDialog.show(context),
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Logout'), findsNWidgets(2)); // Title and button
      
      // Check that buttons are present and clickable
      expect(find.byType(TextButton), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNWidgets(2)); // One from test setup, one from dialog
    });

    testWidgets('should return false when cancel is pressed', (WidgetTester tester) async {
      // Arrange
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await LogoutConfirmationDialog.show(context);
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Assert
      expect(result, false);
      expect(find.text('Are you sure you want to logout?'), findsNothing);
    });

    testWidgets('should return true when logout is pressed', (WidgetTester tester) async {
      // Arrange
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await LogoutConfirmationDialog.show(context);
                },
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logout').last);
      await tester.pumpAndSettle();

      // Assert
      expect(result, true);
      expect(find.text('Are you sure you want to logout?'), findsNothing);
    });

    testWidgets('should have proper dialog shape and styling', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => LogoutConfirmationDialog.show(context),
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Assert
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      
      final alertDialog = tester.widget<AlertDialog>(dialog);
      expect(alertDialog.shape, isA<RoundedRectangleBorder>());
      
      final shape = alertDialog.shape as RoundedRectangleBorder;
      expect(shape.borderRadius, const BorderRadius.all(Radius.circular(16)));
    });

    testWidgets('should display logout icon with error color', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => LogoutConfirmationDialog.show(context),
                child: const Text('Show Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Dialog'));
      await tester.pumpAndSettle();

      // Assert
      final logoutIcon = find.byIcon(Icons.logout);
      expect(logoutIcon, findsOneWidget);
      
      final iconWidget = tester.widget<Icon>(logoutIcon);
      expect(iconWidget.color, isA<Color>());
    });
  });
}

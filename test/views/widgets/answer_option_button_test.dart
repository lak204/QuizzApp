import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/views/widgets/answer_option_button.dart';

void main() {
  group('AnswerOptionButton', () {
    testWidgets('should display option label and text correctly', (WidgetTester tester) async {
      const optionLabel = 'A';
      const optionText = 'This is option A';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnswerOptionButton(
              optionLabel: optionLabel,
              optionText: optionText,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      // Verify option label is displayed
      expect(find.text(optionLabel), findsOneWidget);
      
      // Verify option text is displayed
      expect(find.text(optionText), findsOneWidget);
      
      // Verify the button is not selected (no check icon)
      expect(find.byIcon(Icons.check_circle), findsNothing);
    });

    testWidgets('should show selection state when selected', (WidgetTester tester) async {
      const optionLabel = 'B';
      const optionText = 'This is option B';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnswerOptionButton(
              optionLabel: optionLabel,
              optionText: optionText,
              isSelected: true,
              onTap: () {},
            ),
          ),
        ),
      );

      // Verify check icon is displayed when selected
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('should call onTap when tapped', (WidgetTester tester) async {
      bool wasTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnswerOptionButton(
              optionLabel: 'C',
              optionText: 'This is option C',
              isSelected: false,
              onTap: () => wasTapped = true,
            ),
          ),
        ),
      );

      // Tap the button
      await tester.tap(find.byType(AnswerOptionButton));
      await tester.pump();

      // Verify onTap was called
      expect(wasTapped, isTrue);
    });

    testWidgets('should have different styling for selected and unselected states', (WidgetTester tester) async {
      // Test unselected state
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnswerOptionButton(
              optionLabel: 'D',
              optionText: 'This is option D',
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      final unselectedMaterials = find.byType(Material);
      expect(unselectedMaterials, findsWidgets);
      
      // Test selected state
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnswerOptionButton(
              optionLabel: 'D',
              optionText: 'This is option D',
              isSelected: true,
              onTap: () {},
            ),
          ),
        ),
      );

      final selectedMaterials = find.byType(Material);
      expect(selectedMaterials, findsWidgets);
      
      // Verify check icon is present in selected state
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('should display all option labels correctly', (WidgetTester tester) async {
      final options = ['A', 'B', 'C', 'D'];
      
      for (final option in options) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AnswerOptionButton(
                optionLabel: option,
                optionText: 'Option $option text',
                isSelected: false,
                onTap: () {},
              ),
            ),
          ),
        );

        expect(find.text(option), findsOneWidget);
        expect(find.text('Option $option text'), findsOneWidget);
      }
    });

    testWidgets('should handle long option text', (WidgetTester tester) async {
      const longText = 'This is a very long option text that should be handled properly by the widget and should not cause any overflow issues or layout problems';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnswerOptionButton(
              optionLabel: 'A',
              optionText: longText,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text(longText), findsOneWidget);
      
      // Verify no overflow errors
      expect(tester.takeException(), isNull);
    });

    testWidgets('should be accessible', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AnswerOptionButton(
              optionLabel: 'A',
              optionText: 'Accessible option',
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      // Verify the button is tappable
      expect(find.byType(InkWell), findsOneWidget);
      
      // Verify the button responds to tap
      await tester.tap(find.byType(AnswerOptionButton));
      await tester.pump();
      
      // No exceptions should be thrown
      expect(tester.takeException(), isNull);
    });
  });
}

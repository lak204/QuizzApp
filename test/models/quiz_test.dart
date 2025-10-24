import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/models/quiz.dart';

void main() {
  group('Quiz Model Tests', () {
    late Quiz quiz;
    late DateTime testDate;

    setUp(() {
      testDate = DateTime(2025, 1, 19, 10, 30);
      quiz = Quiz(
        id: 1,
        title: 'Test Quiz',
        importedAt: testDate,
        questionCount: 5,
      );
    });

    test('should create a Quiz instance with all properties', () {
      expect(quiz.id, 1);
      expect(quiz.title, 'Test Quiz');
      expect(quiz.importedAt, testDate);
      expect(quiz.questionCount, 5);
    });

    test('should create a Quiz from Map', () {
      final map = {
        'id': 1,
        'title': 'Test Quiz',
        'importedAt': testDate.toIso8601String(),
        'questionCount': 5,
      };

      final quizFromMap = Quiz.fromMap(map);

      expect(quizFromMap.id, 1);
      expect(quizFromMap.title, 'Test Quiz');
      expect(quizFromMap.importedAt, testDate);
      expect(quizFromMap.questionCount, 5);
    });

    test('should convert Quiz to Map', () {
      final map = quiz.toMap();

      expect(map['id'], 1);
      expect(map['title'], 'Test Quiz');
      expect(map['importedAt'], testDate.toIso8601String());
    });

    test('should create a Quiz from JSON', () {
      final json = {
        'id': 1,
        'title': 'Test Quiz',
        'importedAt': testDate.toIso8601String(),
        'questionCount': 5,
      };

      final quizFromJson = Quiz.fromJson(json);

      expect(quizFromJson.id, 1);
      expect(quizFromJson.title, 'Test Quiz');
      expect(quizFromJson.importedAt, testDate);
      expect(quizFromJson.questionCount, 5);
    });

    test('should convert Quiz to JSON', () {
      final json = quiz.toJson();

      expect(json['id'], 1);
      expect(json['title'], 'Test Quiz');
      expect(json['importedAt'], testDate.toIso8601String());
      expect(json['questionCount'], 5);
    });

    test('should create a copy with updated fields', () {
      final updatedQuiz = quiz.copyWith(
        title: 'Updated Quiz',
        questionCount: 10,
      );

      expect(updatedQuiz.id, 1);
      expect(updatedQuiz.title, 'Updated Quiz');
      expect(updatedQuiz.importedAt, testDate);
      expect(updatedQuiz.questionCount, 10);
    });

    test('should return correct string representation', () {
      final string = quiz.toString();
      expect(string, contains('Quiz'));
      expect(string, contains('Test Quiz'));
      expect(string, contains('5'));
    });

    test('should support equality comparison', () {
      final sameQuiz = Quiz(
        id: 1,
        title: 'Test Quiz',
        importedAt: testDate,
        questionCount: 5,
      );

      final differentQuiz = Quiz(
        id: 2,
        title: 'Different Quiz',
        importedAt: testDate,
        questionCount: 5,
      );

      expect(quiz, equals(sameQuiz));
      expect(quiz, isNot(equals(differentQuiz)));
    });

    test('should have consistent hashCode', () {
      final sameQuiz = Quiz(
        id: 1,
        title: 'Test Quiz',
        importedAt: testDate,
        questionCount: 5,
      );

      expect(quiz.hashCode, equals(sameQuiz.hashCode));
    });
  });
}

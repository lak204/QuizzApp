import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/models/question.dart';

void main() {
  group('Question Model Tests', () {
    late Question question;

    setUp(() {
      question = const Question(
        id: 1,
        quizId: 1,
        questionText: 'What is 2 + 2?',
        optionA: '3',
        optionB: '4',
        optionC: '5',
        optionD: '6',
        correctAnswer: 'B',
      );
    });

    test('should create a Question instance with all properties', () {
      expect(question.id, 1);
      expect(question.quizId, 1);
      expect(question.questionText, 'What is 2 + 2?');
      expect(question.optionA, '3');
      expect(question.optionB, '4');
      expect(question.optionC, '5');
      expect(question.optionD, '6');
      expect(question.correctAnswer, 'B');
    });

    test('should create a Question from Map', () {
      final map = {
        'id': 1,
        'quizId': 1,
        'questionText': 'What is 2 + 2?',
        'optionA': '3',
        'optionB': '4',
        'optionC': '5',
        'optionD': '6',
        'correctAnswer': 'B',
      };

      final questionFromMap = Question.fromMap(map);

      expect(questionFromMap.id, 1);
      expect(questionFromMap.quizId, 1);
      expect(questionFromMap.questionText, 'What is 2 + 2?');
      expect(questionFromMap.optionA, '3');
      expect(questionFromMap.optionB, '4');
      expect(questionFromMap.optionC, '5');
      expect(questionFromMap.optionD, '6');
      expect(questionFromMap.correctAnswer, 'B');
    });

    test('should convert Question to Map', () {
      final map = question.toMap();

      expect(map['id'], 1);
      expect(map['quizId'], 1);
      expect(map['questionText'], 'What is 2 + 2?');
      expect(map['optionA'], '3');
      expect(map['optionB'], '4');
      expect(map['optionC'], '5');
      expect(map['optionD'], '6');
      expect(map['correctAnswer'], 'B');
    });

    test('should create a Question from JSON', () {
      final json = {
        'id': 1,
        'quizId': 1,
        'questionText': 'What is 2 + 2?',
        'optionA': '3',
        'optionB': '4',
        'optionC': '5',
        'optionD': '6',
        'correctAnswer': 'B',
      };

      final questionFromJson = Question.fromJson(json);

      expect(questionFromJson.id, 1);
      expect(questionFromJson.quizId, 1);
      expect(questionFromJson.questionText, 'What is 2 + 2?');
      expect(questionFromJson.optionA, '3');
      expect(questionFromJson.optionB, '4');
      expect(questionFromJson.optionC, '5');
      expect(questionFromJson.optionD, '6');
      expect(questionFromJson.correctAnswer, 'B');
    });

    test('should convert Question to JSON', () {
      final json = question.toJson();

      expect(json['id'], 1);
      expect(json['quizId'], 1);
      expect(json['questionText'], 'What is 2 + 2?');
      expect(json['optionA'], '3');
      expect(json['optionB'], '4');
      expect(json['optionC'], '5');
      expect(json['optionD'], '6');
      expect(json['correctAnswer'], 'B');
    });

    test('should create a copy with updated fields', () {
      final updatedQuestion = question.copyWith(
        questionText: 'What is 3 + 3?',
        correctAnswer: 'C',
      );

      expect(updatedQuestion.id, 1);
      expect(updatedQuestion.quizId, 1);
      expect(updatedQuestion.questionText, 'What is 3 + 3?');
      expect(updatedQuestion.optionA, '3');
      expect(updatedQuestion.optionB, '4');
      expect(updatedQuestion.optionC, '5');
      expect(updatedQuestion.optionD, '6');
      expect(updatedQuestion.correctAnswer, 'C');
    });

    test('should return all options as a list', () {
      final options = question.options;
      expect(options, ['3', '4', '5', '6']);
    });

    test('should return correct option text', () {
      expect(question.correctOptionText, '4');
    });

    test('should validate correct answer format', () {
      expect(question.isValidCorrectAnswer, true);

      final invalidQuestion = question.copyWith(correctAnswer: 'E');
      expect(invalidQuestion.isValidCorrectAnswer, false);
    });

    test('should return correct string representation', () {
      final string = question.toString();
      expect(string, contains('Question'));
      expect(string, contains('What is 2 + 2?'));
      expect(string, contains('B'));
    });

    test('should support equality comparison', () {
      const sameQuestion = Question(
        id: 1,
        quizId: 1,
        questionText: 'What is 2 + 2?',
        optionA: '3',
        optionB: '4',
        optionC: '5',
        optionD: '6',
        correctAnswer: 'B',
      );

      const differentQuestion = Question(
        id: 2,
        quizId: 1,
        questionText: 'What is 2 + 2?',
        optionA: '3',
        optionB: '4',
        optionC: '5',
        optionD: '6',
        correctAnswer: 'B',
      );

      expect(question, equals(sameQuestion));
      expect(question, isNot(equals(differentQuestion)));
    });

    test('should have consistent hashCode', () {
      const sameQuestion = Question(
        id: 1,
        quizId: 1,
        questionText: 'What is 2 + 2?',
        optionA: '3',
        optionB: '4',
        optionC: '5',
        optionD: '6',
        correctAnswer: 'B',
      );

      expect(question.hashCode, equals(sameQuestion.hashCode));
    });
  });
}

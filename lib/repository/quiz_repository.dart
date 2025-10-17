import '../models/quiz_model.dart';
import '../models/question_model.dart';

class QuizRepository {
  Future<List<QuizModel>> getAllQuizzes() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return [
      QuizModel(
        id: '1',
        title: 'Flutter Basics',
        category: 'Programming',
        description: 'Test your Flutter knowledge',
        questions: [
          QuestionModel(
            id: 'q1',
            question: 'What is Flutter?',
            options: ['A framework', 'A language', 'A DB', 'An IDE'],
            correctAnswerIndex: 0,
          ),
          QuestionModel(
            id: 'q2',
            question: 'What language does Flutter use?',
            options: ['Java', 'Kotlin', 'Dart', 'Swift'],
            correctAnswerIndex: 2,
          ),
        ],
      ),
    ];
  }

  Future<List<String>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return ['Programming', 'Math', 'Science'];
  }

  Future<QuizModel> getQuizById(String id) async {
    final all = await getAllQuizzes();
    return all.firstWhere((q) => q.id == id, orElse: () => all.first);
  }

  Future<QuizModel> submitQuizResults(QuizModel quiz) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return quiz;
  }
}

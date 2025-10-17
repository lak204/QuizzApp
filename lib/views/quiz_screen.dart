import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/quiz_viewmodel.dart';
import '../res/widgets/custom_button.dart';
import '../res/widgets/loading_widget.dart';
import '../res/widgets/empty_widget.dart';
import '../utils/app_constants.dart';
import '../utils/app_helpers.dart';
import '../utils/app_colors.dart';
import '../utils/app_strings.dart';

class QuizScreen extends ConsumerWidget {
  final String quizId;

  const QuizScreen({super.key, required this.quizId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(currentQuizProvider);
    final quizNotifier = ref.read(currentQuizProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: quizState.whenOrNull(
          data: (quiz) => Text(
            quiz?.title ?? 'Quiz',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _showExitDialog(context, ref);
          },
        ),
      ),
      body: quizState.when(
        data: (quiz) {
          if (quiz == null) {
            return const EmptyWidget(message: 'Quiz not found');
          }

          if (quiz.isCompleted) {
            return _buildResultsView(context, ref, quiz);
          }

          final currentQuestion = quizNotifier.getCurrentQuestion();
          if (currentQuestion == null) {
            return const EmptyWidget(message: 'No questions available');
          }

          final currentIndex = quizNotifier.currentQuestionIndex;
          final totalQuestions = quiz.questions.length;
          final progress = (currentIndex + 1) / totalQuestions;

          return Column(
            children: [
              // Progress bar
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 6,
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Question counter
                      Text(
                        'Question ${currentIndex + 1} of $totalQuestions',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Question card
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            currentQuestion.question,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Options
                      ...List.generate(
                        currentQuestion.options.length,
                        (index) => _buildOptionCard(
                          context,
                          ref,
                          currentQuestion.options[index],
                          index,
                          currentQuestion.userAnswerIndex,
                          currentQuestion.isAnswered,
                          currentQuestion.correctAnswerIndex,
                          currentIndex,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Navigation buttons
                      Row(
                        children: [
                          if (currentIndex > 0)
                            Expanded(
                              child: CustomButton(
                                text: AppStrings.previous,
                                onPressed: () => quizNotifier.previousQuestion(),
                                isOutlined: true,
                                icon: Icons.arrow_back,
                              ),
                            ),
                          if (currentIndex > 0) const SizedBox(width: 12),
                          Expanded(
                            child: CustomButton(
                              text: currentIndex < totalQuestions - 1
                                  ? AppStrings.next
                                  : AppStrings.finish,
                              onPressed: () {
                                if (currentIndex < totalQuestions - 1) {
                                  quizNotifier.nextQuestion();
                                } else {
                                  _showFinishDialog(context, ref);
                                }
                              },
                              icon: currentIndex < totalQuestions - 1
                                  ? Icons.arrow_forward
                                  : Icons.check,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Loading quiz...'),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(error.toString()),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => ref.refresh(currentQuizProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context,
    WidgetRef ref,
    String option,
    int index,
    int? userAnswer,
    bool isAnswered,
    int correctAnswer,
    int questionIndex,
  ) {
    final isSelected = userAnswer == index;
    final isCorrect = index == correctAnswer;
    
    Color? backgroundColor;
    Color? borderColor;
    
    if (isAnswered) {
      if (isSelected) {
        backgroundColor = isCorrect
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.error.withValues(alpha: 0.1);
        borderColor = isCorrect ? AppColors.success : AppColors.error;
      } else if (isCorrect) {
        backgroundColor = AppColors.success.withValues(alpha: 0.1);
        borderColor = AppColors.success;
      }
    } else if (isSelected) {
  backgroundColor = AppColors.primary.withValues(alpha: 0.1);
      borderColor = AppColors.primary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: isAnswered
            ? null
            : () {
                ref
                    .read(currentQuizProvider.notifier)
                    .answerQuestion(questionIndex, index);
              },
        borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.defaultRadius),
            border: Border.all(
              color: borderColor ?? Colors.grey[300]!,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
          color: (borderColor != null)
                      ? borderColor.withValues(alpha: 0.2)
            : Colors.grey[200],
                ),
                child: Center(
                  child: Text(
                    String.fromCharCode(65 + index), // A, B, C, D
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: borderColor ?? AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (isAnswered && (isSelected || isCorrect))
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect ? AppColors.success : AppColors.error,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsView(BuildContext context, WidgetRef ref, quiz) {
    final score = quiz.score;
    final total = quiz.questions.length;
    final percentage = AppHelpers.calculatePercentage(score, total);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              percentage >= 70 ? Icons.emoji_events : Icons.sentiment_satisfied,
              size: 100,
              color: percentage >= 70 ? AppColors.warning : AppColors.primary,
            ),
            const SizedBox(height: 24),
            const Text(
              'Quiz Completed!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Your Score',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppHelpers.formatScore(score, total),
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            Text(
              AppHelpers.formatPercentage(percentage),
              style: const TextStyle(
                fontSize: 24,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 48),
            CustomButton(
              text: 'Back to Home',
              onPressed: () {
                ref.read(currentQuizProvider.notifier).resetQuiz();
                context.go('/home');
              },
              width: double.infinity,
              icon: Icons.home,
            ),
          ],
        ),
      ),
    );
  }

  void _showFinishDialog(BuildContext context, WidgetRef ref) {
    final quizNotifier = ref.read(currentQuizProvider.notifier);
    final allAnswered = quizNotifier.areAllQuestionsAnswered();

    if (!allAnswered) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Incomplete Quiz'),
          content: const Text('You haven\'t answered all questions. Do you want to finish anyway?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await quizNotifier.submitQuiz();
              },
              child: const Text('Finish'),
            ),
          ],
        ),
      );
    } else {
      quizNotifier.submitQuiz();
    }
  }

  void _showExitDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Quiz'),
        content: const Text('Are you sure you want to exit? Your progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(currentQuizProvider.notifier).resetQuiz();
              Navigator.pop(context);
              context.go('/home');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }
}

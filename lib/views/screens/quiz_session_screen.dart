import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/view_models/quiz_session_viewmodel.dart';
import 'package:simple_quiz_app/views/widgets/answer_option_button.dart';

/// Screen for displaying and interacting with quiz questions
class QuizSessionScreen extends StatefulWidget {
  const QuizSessionScreen({super.key});

  @override
  State<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends State<QuizSessionScreen> {
  bool _hasInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasInitialized) return;
    _hasInitialized = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    int? quizId;
    int? sessionId;
    String? quizUuid;
    String? sessionUuid;
    bool forceNew = false;
    if (args is Map) {
      if (args['quizId'] is int) {
        quizId = args['quizId'];
      } else if (args['quizId'] is String) {
        quizUuid = args['quizId'];
      }
      if (args['sessionId'] is int) {
        sessionId = args['sessionId'];
      } else if (args['sessionId'] is String) {
        sessionUuid = args['sessionId'];
      }
      forceNew = args['forceNew'] as bool? ?? false;
    } else if (args is int) {
      quizId = args;
    }
    final viewModel = Provider.of<QuizSessionViewModel>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (quizUuid != null) {
        viewModel.initializeQuizSupabase(quizUuid, sessionUuid: sessionUuid, forceNew: forceNew);
      } else if (quizId != null) {
        viewModel.initializeQuiz(quizId, sessionId: sessionId, forceNew: forceNew);
      } else {
        viewModel.setError('Invalid quiz/session data.');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<QuizSessionViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.quiz == null) {
              return const Text('Quiz Session');
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  viewModel.quiz!.title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (viewModel.totalQuestions > 0)
                  Text(
                    'Question ${viewModel.currentQuestionNumber} / ${viewModel.totalQuestions}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
                  ),
              ],
            );
          },
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
        ),
      ),
      body: Consumer<QuizSessionViewModel>(
        builder: (context, viewModel, child) {
          return _buildBody(context, viewModel);
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, QuizSessionViewModel viewModel) {
    // Show loading indicator
    if (viewModel.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading quiz...'),
          ],
        ),
      );
    }

    // Show error message
    if (viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                'Error Loading Quiz',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go Back'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Show results view if quiz is completed
    if (viewModel.isQuizCompleted) {
      return _buildResultsView(context, viewModel);
    }

    // Show quiz content
    if (viewModel.currentQuestion != null) {
      return _buildQuizContent(context, viewModel);
    }

    // Fallback - should not reach here
    return const Center(
      child: Text('No question available'),
    );
  }

  Widget _buildQuizContent(BuildContext context, QuizSessionViewModel viewModel) {
    final question = viewModel.currentQuestion!;
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Question text
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                question.questionText,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Answer options
          Expanded(
            child: Column(
              children: [
                AnswerOptionButton(
                  optionLabel: 'A',
                  optionText: question.optionA,
                  isSelected: viewModel.selectedAnswer == 'A',
                  onTap: () => viewModel.selectAnswer('A'),
                ),
                AnswerOptionButton(
                  optionLabel: 'B',
                  optionText: question.optionB,
                  isSelected: viewModel.selectedAnswer == 'B',
                  onTap: () => viewModel.selectAnswer('B'),
                ),
                AnswerOptionButton(
                  optionLabel: 'C',
                  optionText: question.optionC,
                  isSelected: viewModel.selectedAnswer == 'C',
                  onTap: () => viewModel.selectAnswer('C'),
                ),
                AnswerOptionButton(
                  optionLabel: 'D',
                  optionText: question.optionD,
                  isSelected: viewModel.selectedAnswer == 'D',
                  onTap: () => viewModel.selectAnswer('D'),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Navigation buttons
          Row(
            children: [
              // Previous button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: viewModel.hasPreviousQuestion 
                      ? () => viewModel.previousQuestion()
                      : null,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Previous'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Next/Finish button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: viewModel.isCurrentQuestionAnswered 
                      ? () => _handleNextOrFinish(viewModel)
                      : null,
                  icon: Icon(viewModel.hasNextQuestion 
                      ? Icons.arrow_forward 
                      : Icons.check),
                  label: Text(viewModel.hasNextQuestion ? 'Next' : 'Finish Quiz'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  /// Handle next question or finish quiz
  void _handleNextOrFinish(QuizSessionViewModel viewModel) {
    if (viewModel.hasNextQuestion) {
      // Move to next question
      viewModel.nextQuestion();
    } else {
      // Quiz is complete, show results
      viewModel.completeQuiz();
    }
  }
  
  /// Build the results view
  Widget _buildResultsView(BuildContext context, QuizSessionViewModel viewModel) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Quiz title
          if (viewModel.quiz != null)
            Text(
              viewModel.quiz!.title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
          
          const SizedBox(height: 32),
          
          // Completion icon
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            child: Icon(
              Icons.quiz,
              size: 64,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Quiz Complete title
          Text(
            'Quiz Complete!',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 24),
          
          // Score display
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Fraction score
                  Text(
                    viewModel.getScoreFraction(),
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Percentage score
                  Text(
                    viewModel.getScorePercentageString(),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Motivational message
                  Text(
                    viewModel.getScoreMessage(),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 48),
          
          // Action buttons
          Column(
            children: [
              // View Detailed Results button (NEW!)
              if (viewModel.currentSessionId != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to detailed results screen
                      Navigator.pushNamed(
                        context,
                        '/quiz-results',
                        arguments: viewModel.currentSessionId,
                      );
                    },
                    icon: const Icon(Icons.analytics),
                    label: Text(
                      viewModel.hasWrongAnswers 
                          ? 'View Results & Review Wrong Answers (${viewModel.wrongAnswersCount})'
                          : 'View Detailed Results',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: viewModel.hasWrongAnswers
                          ? Colors.orange
                          : Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              
              if (viewModel.currentSessionId != null)
                const SizedBox(height: 16),
              
              // Retry Quiz button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => viewModel.retryQuiz(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry Quiz'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Back to Home button
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    viewModel.backToQuizList();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: const Icon(Icons.home),
                  label: const Text('Back to Home'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

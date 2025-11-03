import 'package:flutter/material.dart';
import '../../../models/quiz_session.dart';
import '../../../models/question.dart';
import '../../../repository/quiz_repository_impl.dart';
import '../../../repository/quiz_repository_supabase.dart';

/// Screen to display quiz results with detailed breakdown
/// Shows score, time taken, and list of questions with answers
/// Allows user to review wrong answers or retake the quiz
class QuizResultsScreen extends StatefulWidget {
  final dynamic sessionId; // int (local) or String (Supabase UUID)

  const QuizResultsScreen({
    super.key,
    required this.sessionId,
  });

  @override
  State<QuizResultsScreen> createState() => _QuizResultsScreenState();
}

class _QuizResultsScreenState extends State<QuizResultsScreen> {
  late Future<Map<String, dynamic>> _resultsFuture;

  @override
  void initState() {
    super.initState();
    _resultsFuture = _loadResults();
  }

  Future<Map<String, dynamic>> _loadResults() async {
    if (widget.sessionId is int) {
      final repository = QuizRepositoryImpl();
      final session = await repository.getQuizSessionById(widget.sessionId as int);
      if (session == null) throw Exception('Quiz session not found');
      final quiz = await repository.getQuizById(session.quizId);
      if (quiz == null) throw Exception('Quiz not found');
      final questions = await repository.getQuestionsByQuizId(session.quizId);
      return {
        'session': session,
        'quiz': quiz,
        'questions': questions,
      };
    } else if (widget.sessionId is String) {
      final supa = QuizRepositorySupabase();
      final m = await supa.fetchSession(widget.sessionId as String);
      if (m == null) throw Exception('Quiz session not found');
      final quizId = m['quiz_id'] as String;
      final quiz = await supa.getQuizByUuid(quizId);
      final questions = await supa.getQuestionsByQuizUuid(quizId);

      // Build a transient QuizSession model from Supabase data for display
      final userAnswersMap = (m['user_answers'] as Map?)?.map((k, v) => MapEntry(int.parse(k.toString()), v.toString())) ?? <int, String>{};
      final session = QuizSession(
        id: null,
        quizId: 0, // not used in UI here
        userId: null,
        startedAt: DateTime.parse(m['started_at'] as String),
        completedAt: m['completed_at'] != null ? DateTime.parse(m['completed_at'] as String) : null,
        score: m['score'] as int?,
        totalQuestions: m['total_questions'] as int?,
        currentQuestionIndex: (m['current_question_index'] as int?) ?? 0,
        userAnswers: userAnswersMap,
        lastUpdatedAt: DateTime.parse(m['last_updated_at'] as String),
      );

      return {
        'session': session,
        'quiz': quiz!,
        'questions': questions,
      };
    } else {
      throw Exception('Unsupported session id type');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            tooltip: 'Go to Home',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _resultsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading results',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;
          final session = data['session'] as QuizSession;
          final quiz = data['quiz'];
          final questions = data['questions'] as List<Question>;

          return _buildResultsContent(context, session, quiz, questions);
        },
      ),
    );
  }

  Widget _buildResultsContent(
    BuildContext context,
    QuizSession session,
    dynamic quiz,
    List<Question> questions,
  ) {
    final score = session.score ?? 0;
    final totalQuestions = session.totalQuestions ?? questions.length;
    final percentage = totalQuestions > 0 
        ? ((score / totalQuestions) * 100).round()
        : 0;

    // Calculate wrong answers
    final wrongAnswers = <Map<String, dynamic>>[];
    for (int i = 0; i < questions.length; i++) {
      final userAnswer = session.userAnswers[i];
      final question = questions[i];
      final correctAnswer = question.correctAnswer.toUpperCase();
      
      if (userAnswer != null && userAnswer.toUpperCase() != correctAnswer) {
        wrongAnswers.add({
          'questionIndex': i,
          'question': question,
          'userAnswer': userAnswer,
          'correctAnswer': correctAnswer,
        });
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Card
          _buildSummaryCard(context, session, quiz, score, totalQuestions, percentage),
          
          const SizedBox(height: 24),
          
          // Action Buttons
          _buildActionButtons(context, wrongAnswers, quiz),
          
          const SizedBox(height: 24),
          
          // Questions Breakdown
          _buildQuestionsBreakdown(context, questions, session.userAnswers),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    QuizSession session,
    dynamic quiz,
    int score,
    int totalQuestions,
    int percentage,
  ) {
    final isPassed = percentage >= 70;
    
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: isPassed
                ? [
                    Colors.green.shade50,
                    Colors.green.shade100,
                  ]
                : [
                    Colors.orange.shade50,
                    Colors.orange.shade100,
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // Icon and Status
            Icon(
              isPassed ? Icons.celebration : Icons.emoji_events,
              size: 64,
              color: isPassed ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 16),
            
            // Title
            Text(
              isPassed ? 'Congratulations! 🎉' : 'Keep Learning! 📚',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isPassed ? Colors.green.shade900 : Colors.orange.shade900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            
            // Quiz Title
            Text(
              quiz.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 24),
            
            // Score Display
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStatItem(
                  context,
                  icon: Icons.check_circle,
                  label: 'Score',
                  value: '$score/$totalQuestions',
                  color: Colors.green,
                ),
                const SizedBox(width: 32),
                _buildStatItem(
                  context,
                  icon: Icons.percent,
                  label: 'Percentage',
                  value: '$percentage%',
                  color: Colors.blue,
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Time Taken
            if (session.formattedTimeElapsed.isNotEmpty)
              _buildStatItem(
                context,
                icon: Icons.timer,
                label: 'Time Taken',
                value: session.formattedTimeElapsed,
                color: Colors.purple,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    List<Map<String, dynamic>> wrongAnswers,
    dynamic quiz,
  ) {
    return Column(
      children: [
        // Review Wrong Answers Button (if any)
        if (wrongAnswers.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/review-wrong-answers',
                  arguments: {
                    'wrongAnswers': wrongAnswers,
                    'quizId': quiz.id,
                  },
                );
              },
              icon: const Icon(Icons.psychology),
              label: Text('Review Wrong Answers (${wrongAnswers.length})'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        
        const SizedBox(height: 12),
        
        // Retake Quiz Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              // Navigate to quiz session with forceNew flag
              Navigator.pushReplacementNamed(
                context,
                '/quiz-session',
                arguments: {
                  'quizId': quiz.id,
                  'forceNew': true,
                },
              );
            },
            icon: const Icon(Icons.replay),
            label: const Text('Retake Quiz'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionsBreakdown(
    BuildContext context,
    List<Question> questions,
    Map<int, String> userAnswers,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Questions Breakdown',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // List of all questions
        ...questions.asMap().entries.map((entry) {
          final index = entry.key;
          final question = entry.value;
          final userAnswer = userAnswers[index];
          final correctAnswer = question.correctAnswer.toUpperCase();
          final isCorrect = userAnswer?.toUpperCase() == correctAnswer;
          
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: isCorrect 
                ? Colors.green.shade50 
                : Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isCorrect ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          isCorrect ? Icons.check : Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Question ${index + 1}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Question Text
                  Text(
                    question.questionText,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Options
                  _buildOption(context, 'A', question.optionA, userAnswer, correctAnswer),
                  _buildOption(context, 'B', question.optionB, userAnswer, correctAnswer),
                  _buildOption(context, 'C', question.optionC, userAnswer, correctAnswer),
                  _buildOption(context, 'D', question.optionD, userAnswer, correctAnswer),
                  
                  // Explanation (if available)
                  if (question.explanation != null && question.explanation!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb,
                            color: Colors.blue.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              question.explanation!,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.blue.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildOption(
    BuildContext context,
    String optionLetter,
    String optionText,
    String? userAnswer,
    String correctAnswer,
  ) {
    final isUserAnswer = userAnswer?.toUpperCase() == optionLetter;
    final isCorrectAnswer = correctAnswer == optionLetter;
    
    Color? backgroundColor;
    Color? borderColor;
    IconData? icon;
    Color? iconColor;
    
    if (isCorrectAnswer) {
      backgroundColor = Colors.green.shade100;
      borderColor = Colors.green.shade700;
      icon = Icons.check_circle;
      iconColor = Colors.green.shade700;
    } else if (isUserAnswer) {
      backgroundColor = Colors.red.shade100;
      borderColor = Colors.red.shade700;
      icon = Icons.cancel;
      iconColor = Colors.red.shade700;
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor ?? Colors.grey.shade300,
          width: borderColor != null ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Text(
            '$optionLetter.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              optionText,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          if (icon != null)
            Icon(icon, color: iconColor, size: 20),
        ],
      ),
    );
  }
}


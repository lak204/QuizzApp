import 'package:flutter/material.dart';
import '../../../models/question.dart';

/// Modern Material 3 Screen to practice wrong answers from a completed quiz
/// Features smooth animations, premium UI, and contextual feedback
class ReviewWrongAnswersScreen extends StatefulWidget {
  final List<Map<String, dynamic>> wrongAnswers;
  final int quizId;

  const ReviewWrongAnswersScreen({
    super.key,
    required this.wrongAnswers,
    required this.quizId,
  });

  @override
  State<ReviewWrongAnswersScreen> createState() => _ReviewWrongAnswersScreenState();
}

class _ReviewWrongAnswersScreenState extends State<ReviewWrongAnswersScreen> 
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  late Map<int, String> _practiceAnswers;
  String? _selectedAnswer;
  bool _showExplanation = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _currentIndex = 0;
    _practiceAnswers = {};
    _selectedAnswer = null;
    _showExplanation = false;
    
    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    _animationController.forward();
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Question get _currentQuestion => 
      widget.wrongAnswers[_currentIndex]['question'] as Question;
  
  String get _correctAnswer => 
      widget.wrongAnswers[_currentIndex]['correctAnswer'] as String;
  
  int get _originalQuestionIndex => 
      widget.wrongAnswers[_currentIndex]['questionIndex'] as int;

  void _selectAnswer(String answer) {
    setState(() {
      _selectedAnswer = answer;
      _practiceAnswers[_currentIndex] = answer;
      _showExplanation = true;
    });
    
    // Restart animation for explanation card
    _animationController.forward(from: 0);
  }

  void _nextQuestion() {
    if (_currentIndex < widget.wrongAnswers.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = _practiceAnswers[_currentIndex];
        _showExplanation = _selectedAnswer != null;
      });
      
      _animationController.forward(from: 0);
    }
  }

  void _previousQuestion() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _selectedAnswer = _practiceAnswers[_currentIndex];
        _showExplanation = _selectedAnswer != null;
      });
      
      _animationController.forward(from: 0);
    }
  }

  void _finishReview() {
    // Calculate improvement
    int correctAnswers = 0;
    for (int i = 0; i < widget.wrongAnswers.length; i++) {
      final practiceAnswer = _practiceAnswers[i];
      final correctAnswer = widget.wrongAnswers[i]['correctAnswer'] as String;
      if (practiceAnswer?.toUpperCase() == correctAnswer.toUpperCase()) {
        correctAnswers++;
      }
    }

    final percentage = widget.wrongAnswers.isNotEmpty
        ? ((correctAnswers / widget.wrongAnswers.length) * 100).round()
        : 0;

    // Show modern summary dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Hero Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: percentage >= 70
                        ? [Colors.green.shade400, Colors.green.shade600]
                        : [Colors.orange.shade400, Colors.orange.shade600],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (percentage >= 70 ? Colors.green : Colors.orange)
                          .withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  percentage >= 70 ? Icons.celebration : Icons.psychology,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(height: 24),
              
              // Title
              Text(
                'Review Complete!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                percentage >= 70
                    ? 'Excellent improvement! 🎉'
                    : 'Keep practicing! 📚',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 24),
              
              // Stats Cards
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildModernStat(
                      context,
                      'Questions Reviewed',
                      '${widget.wrongAnswers.length}',
                      Icons.quiz_outlined,
                    ),
                    const Divider(height: 24),
                    _buildModernStat(
                      context,
                      'Correct This Time',
                      '$correctAnswers/${widget.wrongAnswers.length}',
                      Icons.check_circle_outline,
                    ),
                    const Divider(height: 24),
                    _buildModernStat(
                      context,
                      'Your Score',
                      '$percentage%',
                      Icons.star_outline,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close dialog
                        Navigator.of(context).pop(); // Go back to results
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Done'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close dialog
                        // Restart review
                        setState(() {
                          _currentIndex = 0;
                          _practiceAnswers.clear();
                          _selectedAnswer = null;
                          _showExplanation = false;
                          _animationController.forward(from: 0);
                        });
                      },
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.replay),
                      label: const Text('Retry'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernStat(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 24,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Practice'),
        centerTitle: true,
        actions: [
          // Progress Chip
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentIndex + 1}/${widget.wrongAnswers.length}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      
      body: Column(
        children: [
          // Animated Progress Bar
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            tween: Tween<double>(
              begin: 0,
              end: (_currentIndex + 1) / widget.wrongAnswers.length,
            ),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 4,
              backgroundColor: colorScheme.surfaceContainerHighest,
            ),
          ),
          
          // Main Content with Fade/Slide Animation
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Modern Info Banner
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFFF3E0),
                              Color(0xFFFFE0B2),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.psychology_rounded,
                                color: Colors.orange.shade700,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Practice Mode',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange.shade900,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Learn from mistakes & improve',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.orange.shade800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Question Card
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                          side: BorderSide(
                            color: colorScheme.outline.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Question Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      colorScheme.primary,
                                      colorScheme.primary.withValues(alpha: 0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorScheme.primary.withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  'Question ${_originalQuestionIndex + 1}',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: colorScheme.onPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // Question Text
                              Text(
                                _currentQuestion.questionText,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                              
                              const SizedBox(height: 28),
                              
                              // Options with spacing
                              _buildOption('A', _currentQuestion.optionA),
                              const SizedBox(height: 12),
                              _buildOption('B', _currentQuestion.optionB),
                              const SizedBox(height: 12),
                              _buildOption('C', _currentQuestion.optionC),
                              const SizedBox(height: 12),
                              _buildOption('D', _currentQuestion.optionD),
                            ],
                          ),
                        ),
                      ),
                      
                      // Explanation Card (animated)
                      if (_showExplanation) ...[
                        const SizedBox(height: 20),
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: _buildExplanationCard(),
                          ),
                        ),
                      ],
                      
                      const SizedBox(height: 80), // Space for bottom nav
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      
      // Floating Navigation
      bottomNavigationBar: _buildNavigationButtons(),
    );
  }

  Widget _buildOption(String optionLetter, String optionText) {
    final isSelected = _selectedAnswer?.toUpperCase() == optionLetter;
    final isCorrect = _correctAnswer.toUpperCase() == optionLetter;
    final showResult = _showExplanation;
    
    Color? backgroundColor;
    Color? borderColor;
    IconData? icon;
    Color? iconColor;
    
    if (showResult) {
      if (isCorrect) {
        backgroundColor = Colors.green.shade50;
        borderColor = Colors.green.shade700;
        icon = Icons.check_circle;
        iconColor = Colors.green.shade700;
      } else if (isSelected) {
        backgroundColor = Colors.red.shade50;
        borderColor = Colors.red.shade700;
        icon = Icons.cancel;
        iconColor = Colors.red.shade700;
      }
    } else if (isSelected) {
      backgroundColor = Theme.of(context).colorScheme.primaryContainer;
      borderColor = Theme.of(context).colorScheme.primary;
    }
    
    return InkWell(
      onTap: _showExplanation ? null : () => _selectAnswer(optionLetter),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor ?? Colors.grey.shade300,
            width: borderColor != null ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: borderColor?.withValues(alpha: 0.1) ?? Colors.grey.shade100,
                border: Border.all(
                  color: borderColor ?? Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  optionLetter,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: borderColor ?? Colors.grey.shade700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                optionText,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (icon != null)
              Icon(icon, color: iconColor, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildExplanationCard() {
    final isCorrect = _selectedAnswer?.toUpperCase() == _correctAnswer.toUpperCase();
    
    return Card(
      elevation: 2,
      color: isCorrect ? Colors.green.shade50 : Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCorrect ? Icons.celebration : Icons.lightbulb,
                  color: isCorrect ? Colors.green.shade700 : Colors.blue.shade700,
                ),
                const SizedBox(width: 12),
                Text(
                  isCorrect ? 'Correct! 🎉' : 'Learn & Improve 💡',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isCorrect ? Colors.green.shade900 : Colors.blue.shade900,
                  ),
                ),
              ],
            ),
            
            if (!isCorrect) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade700),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green.shade700),
                    const SizedBox(width: 8),
                    Text(
                      'Correct Answer: $_correctAnswer',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            if (_currentQuestion.explanation != null && 
                _currentQuestion.explanation!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Explanation:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _currentQuestion.explanation!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLastQuestion = _currentIndex == widget.wrongAnswers.length - 1;
    final allAnswered = _practiceAnswers.length == widget.wrongAnswers.length;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Previous Button
            if (_currentIndex > 0)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _previousQuestion,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Back'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            
            if (_currentIndex > 0) const SizedBox(width: 12),
            
            // Next/Finish Button
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: !_showExplanation
                    ? null
                    : isLastQuestion && allAnswered
                        ? _finishReview
                        : !isLastQuestion
                            ? _nextQuestion
                            : null,
                icon: Icon(
                  isLastQuestion && allAnswered
                      ? Icons.check_circle_rounded
                      : Icons.arrow_forward_rounded,
                ),
                label: Text(
                  isLastQuestion && allAnswered
                      ? 'Finish'
                      : 'Next',
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


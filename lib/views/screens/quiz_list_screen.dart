import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/view_models/quiz_list_viewmodel.dart';
import 'package:simple_quiz_app/view_models/auth/logout_viewmodel.dart';
import 'package:simple_quiz_app/views/widgets/quiz_list_item.dart';

/// Main screen displaying the list of available quizzes
class QuizListScreen extends StatefulWidget {
  const QuizListScreen({super.key});

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch quizzes when the screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizListViewModel>().fetchQuizzes();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    final search = (args is Map ? args['search'] as String? : null);
    final viewModel = context.read<QuizListViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (search != null && search.trim().isNotEmpty) {
        viewModel.searchQuizzes(search.trim());
      } else {
        viewModel.fetchQuizzes();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Quizzes'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, '/create-quiz');
            },
            tooltip: 'Create new quiz',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<QuizListViewModel>().refreshQuizzes();
            },
            tooltip: 'Refresh quizzes',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  Navigator.pushNamed(context, '/profile');
                  break;
                case 'settings':
                  Navigator.pushNamed(context, '/settings');
                  break;
                case 'logout':
                  _handleLogout(context);
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person),
                    SizedBox(width: 8),
                    Text('Profile'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.more_vert),
            tooltip: 'More options',
          ),
        ],
      ),
      body: Consumer<QuizListViewModel>(
        builder: (context, viewModel, child) {
          return _buildBody(context, viewModel);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0, // Quizzes tab is active
        onTap: (index) {
          if (index == 1) {
            Navigator.pushReplacementNamed(context, '/import');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.quiz),
            label: 'Quizzes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.upload_file),
            label: 'Import',
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, QuizListViewModel viewModel) {
    // Show loading indicator
    if (viewModel.isLoading && viewModel.quizzes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading quizzes...'),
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
                'Error Loading Quizzes',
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
                onPressed: () => viewModel.fetchQuizzes(),
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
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

    // Show empty state
    if (viewModel.quizzes.isEmpty) {
      return EmptyQuizListWidget(
        onImportTap: () {
          Navigator.pushReplacementNamed(context, '/import');
        },
      );
    }

    // Show quiz list
    return RefreshIndicator(
      onRefresh: () => viewModel.refreshQuizzes(),
      child: Column(
        children: [
          // Success message banner
          if (viewModel.successMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.green.shade50,
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: Colors.green.shade600,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      viewModel.successMessage!,
                      style: TextStyle(
                        color: Colors.green.shade800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: Colors.green.shade600,
                      size: 20,
                    ),
                    onPressed: () {
                      // Clear success message
                      viewModel.reset();
                    },
                  ),
                ],
              ),
            ),
          // Quiz list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: viewModel.quizzes.length,
              itemBuilder: (context, index) {
                final quiz = viewModel.quizzes[index];
                return QuizListItem(
                  quiz: quiz,
                  onTap: () => _onQuizTap(context, quiz),
                  onDelete: () => _onQuizDelete(context, viewModel, quiz),
                  onEdit: () => _onQuizEdit(context, quiz),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Handle quiz item tap
  void _onQuizTap(BuildContext context, quiz) {
    // Navigate to quiz session screen with quiz ID
    Navigator.pushNamed(
      context,
      '/quiz-session',
      arguments: quiz.id,
    );
  }

  /// Handle quiz deletion
  void _onQuizDelete(BuildContext context, QuizListViewModel viewModel, quiz) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Quiz'),
        content: Text('Are you sure you want to delete "${quiz.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              viewModel.deleteQuiz(quiz.id!);
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  /// Handle quiz edit
  void _onQuizEdit(BuildContext context, quiz) async {
    final result = await Navigator.pushNamed(
      context,
      '/edit-quiz',
      arguments: quiz.id,
    );
    if (result == true && context.mounted) {
      // Refresh list to reflect edits
      context.read<QuizListViewModel>().refreshQuizzes();
    }
  }

  /// Handle logout action
  void _handleLogout(BuildContext context) {
    try {
      // Use provided LogoutViewModel and perform logout
      final logoutViewModel = context.read<LogoutViewModel>();
      logoutViewModel.performLogout(context);
    } catch (e) {
      // Fallback if Provider is not available
      debugPrint('Logout error: $e');
      // Navigate to login screen directly
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    }
  }
}

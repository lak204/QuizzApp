import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';
import 'package:simple_quiz_app/view_models/auth/logout_viewmodel.dart';
import 'package:simple_quiz_app/view_models/profile/profile_viewmodel.dart';
import 'package:simple_quiz_app/view_models/settings/settings_viewmodel.dart';
import 'package:simple_quiz_app/view_models/theme_viewmodel.dart';
import 'package:simple_quiz_app/models/settings.dart';
import 'package:simple_quiz_app/repository/quiz_repository_impl.dart';
import 'package:simple_quiz_app/views/widgets/quiz/quiz_privacy_badge.dart';
import 'package:simple_quiz_app/views/widgets/quiz/quiz_tags_display.dart';

/// Home screen with main navigation and quick access features
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const _HomeTab(),
    const _ProfileTab(),
    const _SettingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// Home tab content
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QuizMaster'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // TODO: Implement notifications
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            _buildWelcomeSection(context),
            
            const SizedBox(height: 24),
            
            // Quick Actions
            _buildQuickActions(context),
            
            const SizedBox(height: 24),
            
            // Public Quizzes Section (NEW)
            _buildPublicQuizzesSection(context),
            
            const SizedBox(height: 24),
            
            // My Quizzes Section (UPDATED - only user's quizzes)
            _buildMyQuizzesSection(context),
            
            const SizedBox(height: 24),
            
            // Recent Activity (ENHANCED - with resume button)
            _buildRecentActivity(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            user?.email ?? 'Quiz Master',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Ready to learn something new today?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                icon: Icons.quiz,
                title: 'Take Quiz',
                subtitle: 'Start a quiz',
                onTap: () {
                  Navigator.pushNamed(context, '/quiz-list');
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                icon: Icons.add,
                title: 'Create Quiz',
                subtitle: 'Make new quiz',
                onTap: () {
                  Navigator.pushNamed(context, '/create-quiz');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                icon: Icons.upload_file,
                title: 'Import Quiz',
                subtitle: 'From Excel file',
                onTap: () {
                  Navigator.pushNamed(context, '/import');
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                icon: Icons.search,
                title: 'Search',
                subtitle: 'Find quizzes',
                onTap: () {
                  // TODO: Implement search
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // NEW: Public Quizzes Section
  Widget _buildPublicQuizzesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '🌐 Public Quizzes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/quiz-list');
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FutureBuilder(
          future: _loadPublicQuizzes(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading public quizzes',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              );
            }

            final quizzes = snapshot.data;
            if (quizzes == null || quizzes.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.public_off,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No public quizzes available',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Check back later for public quizzes!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            // Show first 5 public quizzes
            final displayQuizzes = quizzes.take(5).toList();
            return Column(
              children: displayQuizzes.map((quiz) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                      child: Icon(
                        Icons.public,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    title: Text(quiz.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${quiz.questionCount} questions${quiz.category != null ? ' • ${quiz.category}' : ''}',
                        ),
                        if (quiz.tags.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          QuizTagsDisplay(
                            tags: quiz.tags,
                            maxTags: 2,
                            compact: true,
                          ),
                        ],
                      ],
                    ),
                    isThreeLine: quiz.tags.isNotEmpty,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/quiz-session',
                        arguments: quiz.id,
                      );
                    },
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // UPDATED: My Quizzes Section (only user's quizzes)
  Widget _buildMyQuizzesSection(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final userId = authService.currentUser?.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '📚 My Quizzes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/quiz-list');
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FutureBuilder(
          future: _loadUserQuizzes(userId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading your quizzes',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              );
            }

            final quizzes = snapshot.data;
            if (userId == null) {
              // Not logged in
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.login,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Login to see your quizzes',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create your own quizzes and track your progress!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/login');
                        },
                        child: const Text('Login'),
                      ),
                    ],
                  ),
                ),
              );
            }
            
            if (quizzes == null || quizzes.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.quiz_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No quizzes yet',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create your first quiz!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/create-quiz');
                        },
                        child: const Text('Create Quiz'),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Show first 5 user's quizzes
            final displayQuizzes = quizzes.take(5).toList();
            return Column(
              children: displayQuizzes.map((quiz) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      child: Icon(
                        Icons.quiz,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(child: Text(quiz.title)),
                        const SizedBox(width: 8),
                        QuizPrivacyBadge(isPublic: quiz.isPublic, compact: true),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${quiz.questionCount} questions${quiz.category != null ? ' • ${quiz.category}' : ''}',
                        ),
                        if (quiz.tags.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          QuizTagsDisplay(
                            tags: quiz.tags,
                            maxTags: 2,
                            compact: true,
                          ),
                        ],
                      ],
                    ),
                    isThreeLine: quiz.tags.isNotEmpty,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/quiz-session',
                        arguments: quiz.id,
                      );
                    },
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // NEW: Load only public quizzes
  Future<List> _loadPublicQuizzes() async {
    final repository = QuizRepositoryImpl();
    
    try {
      final publicQuizzes = await repository.getPublicQuizzes();
      publicQuizzes.sort((a, b) => b.importedAt.compareTo(a.importedAt));
      return publicQuizzes;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading public quizzes: $e');
      }
      rethrow;
    }
  }

  // NEW: Load only user's quizzes
  Future<List> _loadUserQuizzes(String? userId) async {
    if (userId == null) return [];
    
    final repository = QuizRepositoryImpl();
    
    try {
      final userQuizzes = await repository.getUserQuizzes(userId);
      userQuizzes.sort((a, b) => b.importedAt.compareTo(a.importedAt));
      return userQuizzes;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user quizzes: $e');
      }
      rethrow;
    }
  }

  Widget _buildRecentActivity(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final userId = authService.currentUser?.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🕐 Recent Activity',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        if (userId == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.history,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: const Text('Login to see your activity'),
                    subtitle: const Text('Your quiz history will appear here'),
                  ),
                ],
              ),
            ),
          )
        else
          FutureBuilder(
            future: _loadRecentSessions(userId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading activity',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final sessions = snapshot.data;
              if (sessions == null || sessions.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.history,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: const Text('No recent activity'),
                          subtitle: const Text('Take a quiz to get started!'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Show last 5 sessions
              final displaySessions = sessions.take(5).toList();
              return Column(
                children: displaySessions.map((session) {
                  final quizTitle = session['quizTitle'] ?? 'Unknown Quiz';
                  final score = session['score'] as int?;
                  final totalQuestions = session['totalQuestions'] as int?;
                  final startedAt = DateTime.parse(session['startedAt'] as String);
                  final isCompleted = session['completedAt'] != null;
                  final sessionId = session['sessionId'] as int?;
                  
                  // NEW: Get progress info for in-progress sessions
                  final currentIndex = session['currentQuestionIndex'] as int? ?? 0;
                  final answeredCount = session['answeredCount'] as int? ?? 0;
                  final progressPercentage = totalQuestions != null && totalQuestions > 0
                      ? ((currentIndex / totalQuestions) * 100).round()
                      : 0;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      children: [
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isCompleted
                                ? Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1)
                                : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            child: Icon(
                              isCompleted ? Icons.check_circle : Icons.play_circle_outline,
                              color: isCompleted
                                  ? Theme.of(context).colorScheme.tertiary
                                  : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          title: Text(quizTitle),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isCompleted && score != null && totalQuestions != null
                                    ? 'Score: $score/$totalQuestions • ${_formatDate(startedAt)}'
                                    : 'In Progress • ${_formatDate(startedAt)}',
                              ),
                              // NEW: Show progress for incomplete sessions
                              if (!isCompleted && totalQuestions != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  '$answeredCount/$totalQuestions answered • $progressPercentage% complete',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          isThreeLine: !isCompleted,
                          trailing: !isCompleted
                              ? ElevatedButton.icon(
                                  onPressed: () {
                                    // UPDATED: Navigate with sessionId to resume properly
                                    Navigator.pushNamed(
                                      context,
                                      '/quiz-session',
                                      arguments: {
                                        'quizId': session['quizId'],
                                        'sessionId': sessionId,
                                      },
                                    );
                                  },
                                  icon: const Icon(Icons.play_arrow, size: 16),
                                  label: const Text('Resume'),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                  ),
                                )
                              : null,
                          onTap: isCompleted
                              ? () {
                                  // View results/review wrong answers
                                  if (sessionId != null) {
                                    Navigator.pushNamed(
                                      context,
                                      '/quiz-results',
                                      arguments: sessionId,
                                    );
                                  }
                                }
                              : null,
                        ),
                        // NEW: Progress bar for incomplete sessions
                        if (!isCompleted && totalQuestions != null && totalQuestions > 0)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: LinearProgressIndicator(
                              value: currentIndex / totalQuestions,
                              backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }

  Future<List<Map<String, dynamic>>> _loadRecentSessions(String userId) async {
    final repository = QuizRepositoryImpl();
    
    try {
      return await repository.getRecentQuizSessionsWithDetails(userId, limit: 5);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading recent sessions: $e');
      }
      rethrow;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

/// Settings Tab
class _SettingsTab extends StatefulWidget {
  const _SettingsTab();

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  @override
  void initState() {
    super.initState();
    // Initialize settings when tab loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsViewModel>().initializeSettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          Consumer<SettingsViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.hasUnsavedChanges) {
                return IconButton(
                  icon: const Icon(Icons.save),
                  onPressed: () => _saveSettings(context, viewModel),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<SettingsViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && !viewModel.hasUnsavedChanges) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (viewModel.errorMessage != null) {
            return Center(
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
                    'Error Loading Settings',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    viewModel.errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      viewModel.clearError();
                      viewModel.initializeSettings();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAppearanceSection(context, viewModel),
                const SizedBox(height: 24),
                _buildLanguageSection(context, viewModel),
                const SizedBox(height: 24),
                _buildNotificationSection(context, viewModel),
                const SizedBox(height: 24),
                _buildPrivacySection(context, viewModel),
                const SizedBox(height: 24),
                _buildGeneralSection(context, viewModel),
                const SizedBox(height: 24),
                _buildActionsSection(context, viewModel),
                const SizedBox(height: 24),
                _buildLogoutSection(context),
                const SizedBox(height: 24),
                _buildAboutSection(context),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Build appearance section
  Widget _buildAppearanceSection(BuildContext context, SettingsViewModel viewModel) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, _) {
        return _buildSettingsSection(
          context,
          'Giao Diện',
          Icons.palette,
          [
            _buildListTile(
              context,
              'Theme Mode',
              Icons.dark_mode,
              themeViewModel.getThemeModeName(themeViewModel.themeMode),
              () => _showThemeDialog(context, themeViewModel),
            ),
            const SizedBox(height: 8),
            _buildListTile(
              context,
              'Font Size',
              Icons.text_fields,
              viewModel.settings.fontSize.displayName,
              () => _showFontSizeDialog(context, viewModel),
            ),
          ],
        );
      },
    );
  }

  /// Build language section
  Widget _buildLanguageSection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'Language',
      Icons.language,
      [
        _buildListTile(
          context,
          'Language',
          Icons.translate,
          viewModel.settings.languageCode == 'en' ? 'English' : 'Tiếng Việt',
          () => _showLanguageDialog(context, viewModel),
        ),
      ],
    );
  }

  /// Build notification section
  Widget _buildNotificationSection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'Notifications',
      Icons.notifications,
      [
        _buildSwitchTile(
          context,
          'Push Notifications',
          Icons.notifications_active,
          viewModel.settings.enablePushNotifications,
          (value) => viewModel.updatePushNotifications(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Email Notifications',
          Icons.email,
          viewModel.settings.enableEmailNotifications,
          (value) => viewModel.updateEmailNotifications(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Quiz Reminders',
          Icons.quiz,
          viewModel.settings.enableQuizReminders,
          (value) => viewModel.updateQuizReminders(value),
        ),
      ],
    );
  }

  /// Build privacy section
  Widget _buildPrivacySection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'Privacy',
      Icons.privacy_tip,
      [
        _buildSwitchTile(
          context,
          'Data Sharing',
          Icons.share,
          viewModel.settings.allowDataSharing,
          (value) => viewModel.updateDataSharing(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Analytics',
          Icons.analytics,
          viewModel.settings.allowAnalytics,
          (value) => viewModel.updateAnalytics(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Crash Reports',
          Icons.bug_report,
          viewModel.settings.allowCrashReporting,
          (value) => viewModel.updateCrashReporting(value),
        ),
      ],
    );
  }

  /// Build general section
  Widget _buildGeneralSection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'General',
      Icons.settings,
      [
        _buildSwitchTile(
          context,
          'Haptic Feedback',
          Icons.vibration,
          viewModel.settings.enableHapticFeedback,
          (value) => viewModel.updateHapticFeedback(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Sound Effects',
          Icons.volume_up,
          viewModel.settings.enableSoundEffects,
          (value) => viewModel.updateSoundEffects(value),
        ),
      ],
    );
  }

  /// Build actions section
  Widget _buildActionsSection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'Data Management',
      Icons.storage,
      [
        _buildActionTile(
          context,
          'Export Settings',
          Icons.download,
          () => _exportSettings(context, viewModel),
        ),
        const SizedBox(height: 8),
        _buildActionTile(
          context,
          'Import Settings',
          Icons.upload,
          () => _importSettings(context, viewModel),
        ),
        const SizedBox(height: 8),
        _buildActionTile(
          context,
          'Reset Settings',
          Icons.refresh,
          () => _showResetDialog(context, viewModel),
        ),
      ],
    );
  }

  /// Build logout section
  Widget _buildLogoutSection(BuildContext context) {
    return _buildSettingsSection(
      context,
      'Account',
      Icons.account_circle,
      [
        _buildLogoutTile(context),
      ],
    );
  }

  /// Build about section
  Widget _buildAboutSection(BuildContext context) {
    return _buildSettingsSection(
      context,
      'About',
      Icons.info,
      [
        _buildInfoTile(
          context,
          'App Version',
          '1.0.0',
          Icons.info_outline,
        ),
        const SizedBox(height: 8),
        _buildInfoTile(
          context,
          'Build Number',
          '1',
          Icons.build,
        ),
        const SizedBox(height: 8),
        _buildInfoTile(
          context,
          'Last Updated',
          '2024-01-01',
          Icons.update,
        ),
      ],
    );
  }

  /// Build settings section wrapper
  Widget _buildSettingsSection(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  /// Build switch tile
  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }

  /// Build list tile
  Widget _buildListTile(
    BuildContext context,
    String title,
    IconData icon,
    String subtitle,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  /// Build action tile
  Widget _buildActionTile(
    BuildContext context,
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  /// Build info tile
  Widget _buildInfoTile(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Build logout tile
  Widget _buildLogoutTile(BuildContext context) {
    return InkWell(
      onTap: () => _showLogoutDialog(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Icon(
              Icons.logout,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Sign Out',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  /// Show logout confirmation dialog
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (!mounted) return;
              Navigator.of(context).pop();
              // Use LogoutViewModel for proper logout
              try {
                final logoutViewModel = context.read<LogoutViewModel>();
                await logoutViewModel.performLogout(context);
              } catch (e) {
                // Fallback if Provider is not available
                print('Logout error: $e');
                if (!mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              }
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  /// Save settings
  Future<void> _saveSettings(BuildContext context, SettingsViewModel viewModel) async {
    final success = await viewModel.saveSettings();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Settings saved successfully' : 'Failed to save settings',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  /// Export settings
  Future<void> _exportSettings(BuildContext context, SettingsViewModel viewModel) async {
    final settingsJson = await viewModel.exportSettings();
    if (context.mounted) {
      if (settingsJson != null) {
        // TODO: Implement file export functionality
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings export feature coming soon'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to export settings'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Import settings
  Future<void> _importSettings(BuildContext context, SettingsViewModel viewModel) async {
    // TODO: Implement file import functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings import feature coming soon'),
      ),
    );
  }

  /// Show reset dialog
  void _showResetDialog(BuildContext context, SettingsViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text('Are you sure you want to reset all settings to default?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              viewModel.resetToDefaults();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  /// Show language dialog
  void _showLanguageDialog(BuildContext context, SettingsViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English'),
              onTap: () {
                Navigator.of(context).pop();
                viewModel.updateLanguageCode('en');
              },
            ),
            ListTile(
              title: const Text('Tiếng Việt'),
              onTap: () {
                Navigator.of(context).pop();
                viewModel.updateLanguageCode('vi');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Helper to get theme mode display name
  /// Show theme dialog
  void _showThemeDialog(BuildContext context, ThemeViewModel themeViewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn Giao Diện'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('☀️ Sáng'),
              value: ThemeMode.light,
              groupValue: themeViewModel.themeMode,
              onChanged: (value) {
                if (value != null) {
                  themeViewModel.setThemeMode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('🌙 Tối'),
              value: ThemeMode.dark,
              groupValue: themeViewModel.themeMode,
              onChanged: (value) {
                if (value != null) {
                  themeViewModel.setThemeMode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('⚙️ Theo Hệ Thống'),
              value: ThemeMode.system,
              groupValue: themeViewModel.themeMode,
              onChanged: (value) {
                if (value != null) {
                  themeViewModel.setThemeMode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Show font size dialog
  void _showFontSizeDialog(BuildContext context, SettingsViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Font Size'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Small'),
              onTap: () {
                Navigator.of(context).pop();
                viewModel.updateFontSize(FontSize.small);
              },
            ),
            ListTile(
              title: const Text('Medium'),
              onTap: () {
                Navigator.of(context).pop();
                viewModel.updateFontSize(FontSize.medium);
              },
            ),
            ListTile(
              title: const Text('Large'),
              onTap: () {
                Navigator.of(context).pop();
                viewModel.updateFontSize(FontSize.large);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTab extends StatefulWidget {
  const _ProfileTab();

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  @override
  void initState() {
    super.initState();
    // Initialize profile data when tab loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileViewModel>().initializeProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ProfileViewModel>().refreshProfile();
            },
          ),
        ],
      ),
      body: Consumer<ProfileViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && !viewModel.hasUser) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (viewModel.errorMessage != null && !viewModel.hasUser) {
            return Center(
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
                    'Error Loading Profile',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    viewModel.errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                      viewModel.clearError();
                      viewModel.initializeProfile();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (!viewModel.hasUser) {
            return const Center(
              child: Text('No user profile found'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await viewModel.refreshProfile();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildUserInfoCard(context, viewModel),
                  const SizedBox(height: 16),
                  _buildStatisticsCard(context, viewModel),
                  const SizedBox(height: 16),
                  _buildActionButtons(context, viewModel),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Build user information card
  Widget _buildUserInfoCard(BuildContext context, ProfileViewModel viewModel) {
    final user = viewModel.user!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  backgroundImage: user.hasAvatar ? NetworkImage(user.avatarUrl!) : null,
                  child: user.hasAvatar
                      ? null
                      : Text(
                          user.initials,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayNameOrEmail,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
            ),
            const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Member for ${user.formattedAccountAge}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build statistics card
  Widget _buildStatisticsCard(BuildContext context, ProfileViewModel viewModel) {
    final statistics = viewModel.statistics;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (statistics != null) ...[
              _buildStatRow(
                context,
                'Quizzes Created',
                statistics.totalQuizzesCreated.toString(),
                Icons.quiz,
              ),
              const SizedBox(height: 12),
              _buildStatRow(
                context,
                'Quizzes Taken',
                statistics.totalQuizzesTaken.toString(),
                Icons.play_arrow,
              ),
              const SizedBox(height: 12),
              _buildStatRow(
                context,
                'Average Score',
                statistics.formattedAverageScore,
                Icons.trending_up,
              ),
              const SizedBox(height: 12),
              _buildStatRow(
                context,
                'Accuracy',
                statistics.formattedAccuracy,
                Icons.track_changes,
              ),
            ] else ...[
              const Center(
                child: CircularProgressIndicator(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Build individual statistic row
  Widget _buildStatRow(BuildContext context, String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  /// Build action buttons
  Widget _buildActionButtons(BuildContext context, ProfileViewModel viewModel) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Account Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildActionButton(
              context,
              'Edit Profile',
              Icons.edit,
              () async {
                final result = await Navigator.of(context).pushNamed('/edit-profile');
                // Refresh profile if edit was successful
                if (result == true && mounted) {
                  context.read<ProfileViewModel>().refreshProfile();
                }
              },
            ),
            const SizedBox(height: 8),
            _buildActionButton(
              context,
              'Change Password',
              Icons.lock,
              () async {
                final result = await Navigator.of(context).pushNamed('/change-password');
                // Show success message if password was changed
                if (result == true && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password changed successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Build individual action button
  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDestructive
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  /// Show coming soon dialog for unimplemented features
  void _showComingSoonDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming Soon'),
        content: Text('$feature feature is coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

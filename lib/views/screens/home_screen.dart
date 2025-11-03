import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';
import 'package:simple_quiz_app/view_models/quiz_list_viewmodel.dart';
import 'package:simple_quiz_app/view_models/auth/logout_viewmodel.dart';
import 'package:simple_quiz_app/view_models/profile/profile_viewmodel.dart';
import 'package:simple_quiz_app/view_models/settings/settings_viewmodel.dart';
import 'package:simple_quiz_app/models/settings.dart';
import 'package:simple_quiz_app/models/quiz.dart';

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
class _HomeTab extends StatefulWidget {
  const _HomeTab();
  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  late QuizListViewModel _quizListViewModel;
  String? _userId;
  StreamSubscription? _authSub;

  // --- Thêm biến trạng thái recent activity ---
  List<Map<String, dynamic>> _recentActivities = [];
  bool _activityLoading = false;
  String? _activityError;

  // Thêm biến:
  List<Quiz> _publicQuizzes = [];
  bool _publicLoading = false;
  String? _publicError;

  @override
  void initState() {
    super.initState();
    final authService = Provider.of<AuthService>(context, listen: false);
    _userId = authService.currentUser?.id;
    _quizListViewModel = QuizListViewModel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_userId != null) {
        _quizListViewModel.fetchUserQuizzes(_userId!);
        fetchRecentActivities(_userId!);
      } else {
        _quizListViewModel.fetchQuizzes();
      }
      fetchPublicQuizzes();
    });

    // Listen for auth changes to refresh My Quizzes when user becomes available
    _authSub = authService.authStateChanges.listen((_) {
      final newUserId = authService.currentUser?.id;
      if (newUserId != null && newUserId != _userId) {
        setState(() {
          _userId = newUserId;
        });
        _quizListViewModel.fetchUserQuizzes(newUserId);
        fetchRecentActivities(newUserId);
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  Future<void> fetchRecentActivities(String userId) async {
    setState(() {
      _activityLoading = true;
      _activityError = null;
    });
    try {
      // Sửa đoạn này, dùng getter quizRepository
      final repo = _quizListViewModel.quizRepository;
      final result = await repo.getRecentQuizSessionsWithDetails(userId, limit: 5);
      setState(() {
        _recentActivities = result;
        _activityLoading = false;
      });
    } catch (e) {
      setState(() {
        _activityError = 'Failed to load recent activity';
        _activityLoading = false;
      });
    }
  }

  Future<void> fetchPublicQuizzes() async {
    setState(() {
      _publicLoading = true;
      _publicError = null;
    });
    try {
      final publicList = await _quizListViewModel.quizRepository.getPublicQuizzes();
      setState(() {
        // Defensive filter to ensure only truly public quizzes are shown
        _publicQuizzes = publicList.where((q) => q.isPublic).toList();
        _publicLoading = false;
      });
    } catch (e) {
      setState(() {
        _publicError = 'Failed to load public quizzes';
        _publicLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QuizMaster'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeSection(context),
            const SizedBox(height: 24),
            _buildQuickActions(context),
            const SizedBox(height: 24),
            _buildPublicQuizzesSection(context),
            const SizedBox(height: 24),
            _buildMyQuizzesSection(context),
            const SizedBox(height: 24),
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
            Theme.of(context).colorScheme.primary.withAlpha((0.8 * 255).toInt()),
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
              color: Colors.white.withAlpha((0.9 * 255).toInt()),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Ready to learn something new today?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withAlpha((0.8 * 255).toInt()),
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
                  Navigator.pushNamed(context, '/quiz-list').then((_) {
                    if (_userId != null) {
                      _quizListViewModel.fetchUserQuizzes(_userId!);
                      fetchRecentActivities(_userId!);
                    } else {
                      _quizListViewModel.fetchQuizzes();
                    }
                    fetchPublicQuizzes();
                  });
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
                  Navigator.pushNamed(context, '/create-quiz').then((result) {
                    if (result == true) {
                      if (_userId != null) {
                        _quizListViewModel.fetchUserQuizzes(_userId!);
                        fetchRecentActivities(_userId!);
                      } else {
                        _quizListViewModel.fetchQuizzes();
                      }
                      fetchPublicQuizzes();
                    }
                  });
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
                  Navigator.pushNamed(context, '/import').then((result) {
                    // Regardless of result, refresh lists after potential import
                    if (_userId != null) {
                      _quizListViewModel.fetchUserQuizzes(_userId!);
                      fetchRecentActivities(_userId!);
                    } else {
                      _quizListViewModel.fetchQuizzes();
                    }
                    fetchPublicQuizzes();
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                context,
                icon: Icons.search,
                title: 'Search Quiz',
                subtitle: 'Find quizzes',
                onTap: () {
                  Navigator.pushNamed(context, '/search-detail').then((_) {
                    // Refresh lists on return in case user started a session from search
                    if (_userId != null) {
                      _quizListViewModel.fetchUserQuizzes(_userId!);
                      fetchRecentActivities(_userId!);
                    } else {
                      _quizListViewModel.fetchQuizzes();
                    }
                    fetchPublicQuizzes();
                  });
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
                  color: Theme.of(context).colorScheme.onSurface.withAlpha((0.6 * 255).toInt()),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyQuizzesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Quizzes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/quiz-list').then((_) {
                  if (_userId != null) {
                    _quizListViewModel.fetchUserQuizzes(_userId!);
                    fetchRecentActivities(_userId!);
                  } else {
                    _quizListViewModel.fetchQuizzes();
                  }
                  fetchPublicQuizzes();
                });
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ChangeNotifierProvider.value(
          value: _quizListViewModel,
          child: Consumer<QuizListViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (viewModel.quizzes.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.quiz_outlined,
                          size: 48,
                          color: Theme.of(context).colorScheme.onSurface.withAlpha((0.4 * 255).toInt()),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No quizzes yet',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create your first quiz to get started!',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withAlpha((0.6 * 255).toInt()),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/create-quiz').then((_) {
                              if (_userId != null) {
                                _quizListViewModel.fetchUserQuizzes(_userId!);
                                fetchRecentActivities(_userId!);
                              } else {
                                _quizListViewModel.fetchQuizzes();
                              }
                              fetchPublicQuizzes();
                            });
                          },
                          child: const Text('Create Quiz'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final displayQuizzes = viewModel.quizzes.take(3).toList();
              return Column(
                children: displayQuizzes.map((quiz) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary.withAlpha((0.1 * 255).toInt()),
                        child: Icon(
                          Icons.quiz,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Text(quiz.title),
                      subtitle: Text('${quiz.questionCount} questions'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/quiz-session',
                          arguments: quiz.id,
                        ).then((_) {
                          if (_userId != null) {
                            _quizListViewModel.fetchUserQuizzes(_userId!);
                          } else {
                            _quizListViewModel.fetchQuizzes();
                          }
                          if (_userId != null) {
                            fetchRecentActivities(_userId!);
                          }
                        });
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    if (_activityLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_activityError != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(_activityError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
      );
    }
    if (_recentActivities.isEmpty) {
      return Card(
          child: Padding(
          padding: const EdgeInsets.all(24),
            child: Column(
              children: [
              Icon(Icons.history, size: 40, color: Theme.of(context).colorScheme.onSurface.withAlpha((0.4 * 255).toInt())),
              const SizedBox(height: 16),
              const Text('No recent activity', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text('Your quiz history will appear here', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withAlpha((0.6 * 255).toInt()),
              ), textAlign: TextAlign.center),
            ],
          ),
        ),
                      );
                    }
    // Sắp xếp luôn theo lastUpdatedAt mới nhất trước
    final sortedActivities = _recentActivities.toList();
    sortedActivities.sort((a, b) => ((b['lastUpdatedAt'] ?? '') as String).compareTo((a['lastUpdatedAt'] ?? '') as String));
                    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
        Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...sortedActivities.take(5).map((activity) {
          final isCompleted = activity['isCompleted'] == true || activity['isCompleted'] == 1;
          final answeredCount = activity['answeredQuestionsCount'] as int? ?? 
                                (activity['userAnswers'] != null && activity['userAnswers'].toString() != '{}' 
                                  ? 1 : 0); // Fallback: at least 1 if has answers
          final totalQuestions = activity['totalQuestions'] as int? ?? 0;
          final percent = activity['progressPercentage'] as int? ?? 
                         (totalQuestions > 0 ? ((answeredCount / totalQuestions) * 100).round() : 0);
          final score = activity['score'];
          final quizTitle = activity['quizTitle'] ?? 'Untitled Quiz';
          final updatedAt = activity['lastUpdatedAt'] ?? activity['startedAt'] ?? '';
          // Ensure to extract quizId and sessionId correctly
          final quizId = activity['quizId'] ?? activity['quiz_id'];
          final sessionId = activity['sessionId'] ?? activity['id'];
          
          // Build subtitle with progress info
          String sub = '';
          Widget trailingIcon;
          if (isCompleted) {
            // Completed: Show score and completion status
            sub = 'Completed';
            if (score != null) {
              sub += ' • Score: $score/${totalQuestions > 0 ? totalQuestions : '?'}';
            }
            sub += ' • $answeredCount/$totalQuestions questions ($percent%)';
            trailingIcon = const Icon(Icons.check_circle, color: Colors.green);
          } else {
            // In progress: Show current progress
            sub = 'In progress • $answeredCount/$totalQuestions questions ($percent%)';
            trailingIcon = Icon(Icons.timelapse, color: Theme.of(context).colorScheme.secondary);
          }
          
          // Add time info
          if (updatedAt.toString().isNotEmpty) {
            try {
              final dateTimeStr = updatedAt.toString();
              if (dateTimeStr.contains('T')) {
                sub += '\n${dateTimeStr.substring(0, 19).replaceFirst("T", " ")}';
              } else {
                sub += '\n$dateTimeStr';
              }
            } catch (e) {
              // Ignore date parsing errors
            }
          }
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
                          leading: CircleAvatar(
                backgroundColor: isCompleted
                  ? Colors.green.withAlpha((0.15 * 255).toInt())
                  : Theme.of(context).colorScheme.secondary.withAlpha((0.12 * 255).toInt()),
                child: isCompleted
                  ? const Icon(Icons.check, color: Colors.green)
                  : const Icon(Icons.timelapse, color: Colors.orangeAccent),
                          ),
              title: Text(quizTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(sub),
              trailing: trailingIcon,
              onTap: () {
                if (quizId != null && sessionId != null) {
                  Navigator.pushNamed(
                    context,
                    '/quiz-session',
                    arguments: {
                      'quizId': quizId,
                      'sessionId': sessionId,
                    },
                  ).then((_) => fetchRecentActivities(_userId!));
                } else if (quizId != null) {
                  // Fallback: only quizId
                  Navigator.pushNamed(
                    context,
                    '/quiz-session',
                    arguments: {
                      'quizId': quizId,
                  },
                  ).then((_) => fetchRecentActivities(_userId!));
                }
              },
            ),
          );
        })
      ],
    );
  }

  Widget _buildPublicQuizzesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
              'Public Quizzes',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/quiz-list', arguments: {'public': true}).then((_) => fetchPublicQuizzes());
              },
              child: const Text('View All'),
                ),
              ],
            ),
        const SizedBox(height: 16),
        if (_publicLoading)
          const Center(child: CircularProgressIndicator()),
        if (_publicError != null)
          Text(_publicError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        if (!_publicLoading && _publicError == null)
          if (_publicQuizzes.isEmpty)
            const Text('No public quizzes available'),
        if (_publicQuizzes.isNotEmpty)
          Column(
            children: _publicQuizzes.take(3).map((quiz) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.secondary.withAlpha((0.1 * 255).toInt()),
                    child: Icon(
                      Icons.public,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  title: Text(quiz.title),
                  subtitle: Text('${quiz.questionCount} questions'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(context, '/quiz-session', arguments: quiz.id).then((_) {
                      fetchPublicQuizzes();
                      if (_userId != null) {
                        fetchRecentActivities(_userId!);
                      }
                    });
                  },
            ),
              );
            }).toList(),
      ),
      ],
    );
  }
}

/// Placeholder tabs for other navigation items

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
    return _buildSettingsSection(
      context,
      'Appearance',
      Icons.palette,
      [
        _buildListTile(
          context,
          'Theme Mode',
          Icons.dark_mode,
          _getThemeModeName(viewModel.settings.themeMode),
          () => _showThemeDialog(context, viewModel),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Follow System Theme',
          Icons.settings_system_daydream,
          viewModel.settings.followSystemTheme,
          (value) => viewModel.updateFollowSystemTheme(value),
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
          viewModel.settings.languageCode == 'en' ? 'English' : 'Vietnamese',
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
              final navigator = Navigator.of(context);
              final logoutContext = context;
              navigator.pop();
              // Use LogoutViewModel for proper logout
              try {
                final logoutViewModel = logoutContext.read<LogoutViewModel>();
                await logoutViewModel.performLogout(logoutContext);
              } catch (e) {
                // Fallback if Provider is not available
                // print('Logout error: $e');
                if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
                }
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
  String _getThemeModeName(String themeMode) {
    switch (themeMode) {
      case 'light':
        return 'Light';
      case 'dark':
        return 'Dark';
      case 'system':
      default:
        return 'System';
    }
  }

  /// Show theme dialog
  void _showThemeDialog(BuildContext context, SettingsViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Light'),
              onTap: () {
                Navigator.of(context).pop();
                viewModel.updateThemeMode(ThemeMode.light);
              },
            ),
            ListTile(
              title: const Text('Dark'),
              onTap: () {
                Navigator.of(context).pop();
                viewModel.updateThemeMode(ThemeMode.dark);
              },
            ),
            ListTile(
              title: const Text('System'),
              onTap: () {
                Navigator.of(context).pop();
                viewModel.updateThemeMode(ThemeMode.system);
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
              () {
                final profileContext = context;
                Navigator.pushNamed(profileContext, '/edit-profile').then((_) {
                  if (mounted) {
                    profileContext.read<ProfileViewModel>().initializeProfile(); // Reload lại sau khi thực hiện action
                  }
                });
              },
            ),
            const SizedBox(height: 8),
            _buildActionButton(
              context,
              'Change Password',
              Icons.lock,
              () {
                final passwordContext = context;
                Navigator.pushNamed(passwordContext, '/change-password').then((_) {
                  if (mounted) {
                    passwordContext.read<ProfileViewModel>().initializeProfile(); // Reload lại
                  }
                });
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

}

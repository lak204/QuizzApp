import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_quiz_app/view_models/settings/settings_viewmodel.dart';
import 'package:simple_quiz_app/view_models/auth/logout_viewmodel.dart';
import 'package:simple_quiz_app/models/settings.dart' as app_settings;

/// Screen for displaying and managing app settings
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize settings when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsViewModel>().initializeSettings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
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
                // Language section disabled - English only
                // _buildLanguageSection(context, viewModel),
                // const SizedBox(height: 24),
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

  /// Build appearance settings section
  Widget _buildAppearanceSection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'Appearance',
      Icons.palette,
      [
        _buildThemeModeTile(context, viewModel),
        const SizedBox(height: 8),
        _buildFontSizeTile(context, viewModel),
      ],
    );
  }

  /// Build language settings section
  Widget _buildLanguageSection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'Language',
      Icons.language,
      [
        _buildLanguageTile(context, viewModel),
      ],
    );
  }

  /// Build notification settings section
  Widget _buildNotificationSection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'Notifications',
      Icons.notifications,
      [
        _buildSwitchTile(
          context,
          'Push Notifications',
          'Receive push notifications',
          Icons.notifications_active,
          viewModel.enablePushNotifications,
          (value) => viewModel.updatePushNotifications(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Email Notifications',
          'Receive email notifications',
          Icons.email,
          viewModel.enableEmailNotifications,
          (value) => viewModel.updateEmailNotifications(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Quiz Reminders',
          'Get reminders to take quizzes',
          Icons.quiz,
          viewModel.enableQuizReminders,
          (value) => viewModel.updateQuizReminders(value),
        ),
      ],
    );
  }

  /// Build privacy settings section
  Widget _buildPrivacySection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'Privacy',
      Icons.privacy_tip,
      [
        _buildSwitchTile(
          context,
          'Data Sharing',
          'Allow sharing of anonymous usage data',
          Icons.share,
          viewModel.allowDataSharing,
          (value) => viewModel.updateDataSharing(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Analytics',
          'Help improve the app with usage analytics',
          Icons.analytics,
          viewModel.allowAnalytics,
          (value) => viewModel.updateAnalytics(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Crash Reporting',
          'Automatically report crashes to help fix issues',
          Icons.bug_report,
          viewModel.allowCrashReporting,
          (value) => viewModel.updateCrashReporting(value),
        ),
      ],
    );
  }

  /// Build general settings section
  Widget _buildGeneralSection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'General',
      Icons.settings,
      [
        _buildSwitchTile(
          context,
          'Haptic Feedback',
          'Feel vibrations when interacting with the app',
          Icons.vibration,
          viewModel.enableHapticFeedback,
          (value) => viewModel.updateHapticFeedback(value),
        ),
        const SizedBox(height: 8),
        _buildSwitchTile(
          context,
          'Sound Effects',
          'Play sounds for app interactions',
          Icons.volume_up,
          viewModel.enableSoundEffects,
          (value) => viewModel.updateSoundEffects(value),
        ),
      ],
    );
  }

  /// Build actions section
  Widget _buildActionsSection(BuildContext context, SettingsViewModel viewModel) {
    return _buildSettingsSection(
      context,
      'Actions',
      Icons.build,
      [
        _buildActionTile(
          context,
          'Reset to Defaults',
          'Restore all settings to default values',
          Icons.restore,
          () => _showResetDialog(context, viewModel),
        ),
        const SizedBox(height: 8),
        _buildActionTile(
          context,
          'Reset Onboarding',
          'Show onboarding screens again on next launch',
          Icons.replay_circle_filled,
          () => _showResetOnboardingDialog(context),
        ),
        const SizedBox(height: 8),
        _buildActionTile(
          context,
          'Export Settings',
          'Export your settings to a file',
          Icons.download,
          () => _exportSettings(context, viewModel),
        ),
        const SizedBox(height: 8),
        _buildActionTile(
          context,
          'Import Settings',
          'Import settings from a file',
          Icons.upload,
          () => _importSettings(context, viewModel),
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
      ],
    );
  }

  /// Build theme mode selection tile
  Widget _buildThemeModeTile(BuildContext context, SettingsViewModel viewModel) {
    return ListTile(
      leading: const Icon(Icons.brightness_6),
      title: const Text('Theme'),
      subtitle: Text(viewModel.themeMode.displayName),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: () => _showThemeModeDialog(context, viewModel),
    );
  }

  /// Build font size selection tile
  Widget _buildFontSizeTile(BuildContext context, SettingsViewModel viewModel) {
    return ListTile(
      leading: const Icon(Icons.text_fields),
      title: const Text('Font Size'),
      subtitle: Text(viewModel.fontSize.displayName),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: () => _showFontSizeDialog(context, viewModel),
    );
  }

  /// Build language selection tile
  Widget _buildLanguageTile(BuildContext context, SettingsViewModel viewModel) {
    final languageName = viewModel.languageCode == 'en' ? 'English' : 'Tiếng Việt';
    return ListTile(
      leading: const Icon(Icons.language),
      title: const Text('Language'),
      subtitle: Text(languageName),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: () => _showLanguageDialog(context, viewModel),
    );
  }

  /// Build switch tile
  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }

  /// Build action tile
  Widget _buildActionTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios),
      onTap: onTap,
    );
  }

  /// Build info tile
  Widget _buildInfoTile(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(value),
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
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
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

  /// Show theme mode selection dialog
  void _showThemeModeDialog(BuildContext context, SettingsViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeMode.values.map((mode) {
            return RadioListTile<ThemeMode>(
              title: Text(mode.displayName),
              subtitle: Text(mode.description),
              value: mode,
              groupValue: viewModel.themeMode,
              onChanged: (value) {
                if (value != null) {
                  viewModel.updateThemeMode(value);
                  Navigator.of(context).pop();
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// Show font size selection dialog
  void _showFontSizeDialog(BuildContext context, SettingsViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Font Size'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: app_settings.FontSize.values.map((size) {
            return RadioListTile<app_settings.FontSize>(
              title: Text(size.displayName),
              subtitle: Text(size.description),
              value: size,
              groupValue: viewModel.fontSize,
              onChanged: (value) {
                if (value != null) {
                  viewModel.updateFontSize(value);
                  Navigator.of(context).pop();
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// Show language selection dialog
  void _showLanguageDialog(BuildContext context, SettingsViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: viewModel.languageCode,
              onChanged: (value) {
                if (value != null) {
                  viewModel.updateLanguageCode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('Tiếng Việt'),
              value: 'vi',
              groupValue: viewModel.languageCode,
              onChanged: (value) {
                if (value != null) {
                  viewModel.updateLanguageCode(value);
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// Show reset confirmation dialog
  void _showResetDialog(BuildContext context, SettingsViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await viewModel.resetToDefaults();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Settings reset successfully' : 'Failed to reset settings',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  /// Show reset onboarding dialog
  void _showResetOnboardingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.replay_circle_filled, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            const Text('Reset Onboarding'),
          ],
        ),
        content: const Text(
          'The onboarding screens will be shown again the next time you launch the app. You will need to restart the app for this to take effect.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              try {
                // Clear the onboarding completed flag from SharedPreferences
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove('onboarding_completed');
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Onboarding reset successfully. Restart the app to see onboarding screens.'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 4),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to reset onboarding: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Reset'),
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
}

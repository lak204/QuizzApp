import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:simple_quiz_app/data/services/settings_service.dart';
import 'package:simple_quiz_app/models/settings.dart' as settings_model;

/// ViewModel for managing app settings state and operations
class SettingsViewModel extends ChangeNotifier {
  final SettingsService _settingsService;
  
  SettingsViewModel({
    SettingsService? settingsService,
  }) : _settingsService = settingsService ?? SettingsService();
  
  // State management
  settings_model.Settings _settings = const settings_model.Settings();
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasUnsavedChanges = false;
  
  // Getters
  settings_model.Settings get settings => _settings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasUnsavedChanges => _hasUnsavedChanges;
  
  // Theme settings
  ThemeMode get themeMode => _stringToThemeMode(_settings.themeMode);
  bool get followSystemTheme => _settings.followSystemTheme;
  
  // Language settings
  String get languageCode => _settings.languageCode;
  
  // Font size settings
  settings_model.FontSize get fontSize => _settings.fontSize;
  
  // Notification settings
  bool get enablePushNotifications => _settings.enablePushNotifications;
  bool get enableEmailNotifications => _settings.enableEmailNotifications;
  bool get enableQuizReminders => _settings.enableQuizReminders;
  
  // Privacy settings
  bool get allowDataSharing => _settings.allowDataSharing;
  bool get allowAnalytics => _settings.allowAnalytics;
  bool get allowCrashReporting => _settings.allowCrashReporting;
  
  // General settings
  bool get enableHapticFeedback => _settings.enableHapticFeedback;
  bool get enableSoundEffects => _settings.enableSoundEffects;
  
  /// Initialize settings
  Future<void> initializeSettings() async {
    _setLoading(true);
    _clearError();
    
    try {
      _settings = await _settingsService.getSettings();
      _hasUnsavedChanges = false;
    } catch (e) {
      _setError('Failed to load settings');
      if (kDebugMode) {
        print('Error loading settings: $e');
      }
    } finally {
      _setLoading(false);
    }
  }
  
  /// Update theme mode
  Future<void> updateThemeMode(ThemeMode themeMode) async {
    _settings = _settings.copyWith(themeMode: themeMode.name);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update follow system theme setting
  Future<void> updateFollowSystemTheme(bool followSystemTheme) async {
    _settings = _settings.copyWith(followSystemTheme: followSystemTheme);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update language code
  Future<void> updateLanguageCode(String languageCode) async {
    _settings = _settings.copyWith(languageCode: languageCode);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update font size
  Future<void> updateFontSize(settings_model.FontSize fontSize) async {
    _settings = _settings.copyWith(fontSize: fontSize);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update push notifications setting
  Future<void> updatePushNotifications(bool enabled) async {
    _settings = _settings.copyWith(enablePushNotifications: enabled);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update email notifications setting
  Future<void> updateEmailNotifications(bool enabled) async {
    _settings = _settings.copyWith(enableEmailNotifications: enabled);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update quiz reminders setting
  Future<void> updateQuizReminders(bool enabled) async {
    _settings = _settings.copyWith(enableQuizReminders: enabled);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update data sharing setting
  Future<void> updateDataSharing(bool allowed) async {
    _settings = _settings.copyWith(allowDataSharing: allowed);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update analytics setting
  Future<void> updateAnalytics(bool enabled) async {
    _settings = _settings.copyWith(allowAnalytics: enabled);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update crash reporting setting
  Future<void> updateCrashReporting(bool enabled) async {
    _settings = _settings.copyWith(allowCrashReporting: enabled);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update haptic feedback setting
  Future<void> updateHapticFeedback(bool enabled) async {
    _settings = _settings.copyWith(enableHapticFeedback: enabled);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Update sound effects setting
  Future<void> updateSoundEffects(bool enabled) async {
    _settings = _settings.copyWith(enableSoundEffects: enabled);
    _hasUnsavedChanges = true;
    notifyListeners();
  }
  
  /// Save settings to storage
  Future<bool> saveSettings() async {
    if (!_hasUnsavedChanges) return true;
    
    _setLoading(true);
    _clearError();
    
    try {
      final success = await _settingsService.saveSettings(_settings);
      if (success) {
        _hasUnsavedChanges = false;
      } else {
        _setError('Failed to save settings');
      }
      return success;
    } catch (e) {
      _setError('An error occurred while saving settings');
      if (kDebugMode) {
        print('Error saving settings: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Reset settings to defaults
  Future<bool> resetToDefaults() async {
    _setLoading(true);
    _clearError();
    
    try {
      final success = await _settingsService.resetToDefaults();
      if (success) {
        _settings = const settings_model.Settings();
        _hasUnsavedChanges = false;
      } else {
        _setError('Failed to reset settings');
      }
      return success;
    } catch (e) {
      _setError('An error occurred while resetting settings');
      if (kDebugMode) {
        print('Error resetting settings: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Export settings
  Future<String?> exportSettings() async {
    try {
      return await _settingsService.exportSettings();
    } catch (e) {
      _setError('Failed to export settings');
      if (kDebugMode) {
        print('Error exporting settings: $e');
      }
      return null;
    }
  }
  
  /// Import settings
  Future<bool> importSettings(String settingsJson) async {
    _setLoading(true);
    _clearError();
    
    try {
      final success = await _settingsService.importSettings(settingsJson);
      if (success) {
        _settings = await _settingsService.getSettings();
        _hasUnsavedChanges = false;
      } else {
        _setError('Failed to import settings');
      }
      return success;
    } catch (e) {
      _setError('An error occurred while importing settings');
      if (kDebugMode) {
        print('Error importing settings: $e');
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Clear error message
  void clearError() {
    _clearError();
  }
  
  /// Discard unsaved changes
  void discardChanges() {
    _hasUnsavedChanges = false;
    notifyListeners();
  }
  
  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }
  
  /// Clear error message
  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
  
  /// Convert string theme mode to ThemeMode enum
  ThemeMode _stringToThemeMode(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
  
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:simple_quiz_app/view_models/settings/settings_viewmodel.dart';
import 'package:simple_quiz_app/data/services/settings_service.dart';
import 'package:simple_quiz_app/models/settings.dart';

import 'settings_viewmodel_test.mocks.dart';

@GenerateMocks([SettingsService])
void main() {
  group('SettingsViewModel', () {
    late SettingsViewModel viewModel;
    late MockSettingsService mockSettingsService;

    setUp(() {
      mockSettingsService = MockSettingsService();
      viewModel = SettingsViewModel(settingsService: mockSettingsService);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('should initialize with default settings', () {
      expect(viewModel.settings, const Settings());
      expect(viewModel.isLoading, false);
      expect(viewModel.errorMessage, null);
      expect(viewModel.hasUnsavedChanges, false);
    });

    test('should load settings successfully', () async {
      // Arrange
      const testSettings = Settings(
        themeMode: 'dark',
        languageCode: 'vi',
        fontSize: FontSize.large,
      );
      when(mockSettingsService.getSettings())
          .thenAnswer((_) async => testSettings);

      // Act
      await viewModel.initializeSettings();

      // Assert
      expect(viewModel.settings, testSettings);
      expect(viewModel.isLoading, false);
      expect(viewModel.errorMessage, null);
      verify(mockSettingsService.getSettings()).called(1);
    });

    test('should handle settings loading error', () async {
      // Arrange
      when(mockSettingsService.getSettings())
          .thenThrow(Exception('Failed to load settings'));

      // Act
      await viewModel.initializeSettings();

      // Assert
      expect(viewModel.settings, const Settings());
      expect(viewModel.isLoading, false);
      expect(viewModel.errorMessage, 'Failed to load settings');
    });

    test('should update theme mode', () async {
      // Act
      await viewModel.updateThemeMode(ThemeMode.dark);

      // Assert
      expect(viewModel.themeMode, ThemeMode.dark);
      expect(viewModel.hasUnsavedChanges, true);
    });

    test('should update language code', () async {
      // Act
      await viewModel.updateLanguageCode('vi');

      // Assert
      expect(viewModel.languageCode, 'vi');
      expect(viewModel.hasUnsavedChanges, true);
    });

    test('should update font size', () async {
      // Act
      await viewModel.updateFontSize(FontSize.large);

      // Assert
      expect(viewModel.fontSize, FontSize.large);
      expect(viewModel.hasUnsavedChanges, true);
    });

    test('should update notification settings', () async {
      // Act
      await viewModel.updatePushNotifications(false);
      await viewModel.updateEmailNotifications(false);
      await viewModel.updateQuizReminders(false);

      // Assert
      expect(viewModel.enablePushNotifications, false);
      expect(viewModel.enableEmailNotifications, false);
      expect(viewModel.enableQuizReminders, false);
      expect(viewModel.hasUnsavedChanges, true);
    });

    test('should update privacy settings', () async {
      // Act
      await viewModel.updateDataSharing(true);
      await viewModel.updateAnalytics(false);
      await viewModel.updateCrashReporting(false);

      // Assert
      expect(viewModel.allowDataSharing, true);
      expect(viewModel.allowAnalytics, false);
      expect(viewModel.allowCrashReporting, false);
      expect(viewModel.hasUnsavedChanges, true);
    });

    test('should save settings successfully', () async {
      // Arrange
      when(mockSettingsService.saveSettings(any))
          .thenAnswer((_) async => true);
      await viewModel.updateThemeMode(ThemeMode.dark);

      // Act
      final result = await viewModel.saveSettings();

      // Assert
      expect(result, true);
      expect(viewModel.hasUnsavedChanges, false);
      verify(mockSettingsService.saveSettings(any)).called(1);
    });

    test('should handle settings save error', () async {
      // Arrange
      when(mockSettingsService.saveSettings(any))
          .thenAnswer((_) async => false);
      await viewModel.updateThemeMode(ThemeMode.dark);

      // Act
      final result = await viewModel.saveSettings();

      // Assert
      expect(result, false);
      expect(viewModel.errorMessage, 'Failed to save settings');
    });

    test('should reset settings to defaults', () async {
      // Arrange
      when(mockSettingsService.resetToDefaults())
          .thenAnswer((_) async => true);
      await viewModel.updateThemeMode(ThemeMode.dark);

      // Act
      final result = await viewModel.resetToDefaults();

      // Assert
      expect(result, true);
      expect(viewModel.settings, const Settings());
      expect(viewModel.hasUnsavedChanges, false);
      verify(mockSettingsService.resetToDefaults()).called(1);
    });

    test('should handle reset error', () async {
      // Arrange
      when(mockSettingsService.resetToDefaults())
          .thenAnswer((_) async => false);

      // Act
      final result = await viewModel.resetToDefaults();

      // Assert
      expect(result, false);
      expect(viewModel.errorMessage, 'Failed to reset settings');
    });

    test('should clear error message', () {
      // Arrange
      viewModel.updateThemeMode(ThemeMode.dark);
      // Simulate an error by calling a method that might fail
      when(mockSettingsService.saveSettings(any))
          .thenAnswer((_) async => false);
      viewModel.saveSettings();

      // Act
      viewModel.clearError();

      // Assert
      expect(viewModel.errorMessage, null);
    });

    test('should discard unsaved changes', () async {
      // Arrange
      await viewModel.updateThemeMode(ThemeMode.dark);
      expect(viewModel.hasUnsavedChanges, true);

      // Act
      viewModel.discardChanges();

      // Assert
      expect(viewModel.hasUnsavedChanges, false);
    });
  });
}

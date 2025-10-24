import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_quiz_app/data/services/settings_service.dart';
import 'package:simple_quiz_app/models/settings.dart';

import 'settings_service_test.mocks.dart';

@GenerateMocks([SharedPreferences])
void main() {
  group('SettingsService', () {
    late SettingsService settingsService;
    late MockSharedPreferences mockPrefs;

    setUp(() {
      mockPrefs = MockSharedPreferences();
      settingsService = SettingsService();
    });

    test('should return default settings when no settings exist', () async {
      // Arrange
      when(mockPrefs.getString('app_settings')).thenReturn(null);
      when(mockPrefs.getInt('settings_version')).thenReturn(null);

      // Act
      final settings = await settingsService.getSettings();

      // Assert
      expect(settings, const Settings());
    });

    test('should load settings from storage', () async {
      // Arrange
      const testSettings = Settings(
        themeMode: 'dark',
        languageCode: 'vi',
        fontSize: FontSize.large,
        enablePushNotifications: false,
      );
      final settingsJson = testSettings.toJson();
      when(mockPrefs.getString('app_settings'))
          .thenReturn(settingsJson.toString());
      when(mockPrefs.getInt('settings_version')).thenReturn(1);

      // Act
      final settings = await settingsService.getSettings();

      // Assert
      expect(settings.themeMode, 'dark');
      expect(settings.languageCode, 'vi');
      expect(settings.fontSize, FontSize.large);
      expect(settings.enablePushNotifications, false);
    });

    test('should save settings to storage', () async {
      // Arrange
      const testSettings = Settings(
        themeMode: 'light',
        languageCode: 'en',
        fontSize: FontSize.medium,
      );
      when(mockPrefs.setString('app_settings', any))
          .thenAnswer((_) async => true);
      when(mockPrefs.setInt('settings_version', any))
          .thenAnswer((_) async => true);

      // Act
      final result = await settingsService.saveSettings(testSettings);

      // Assert
      expect(result, true);
      verify(mockPrefs.setString('app_settings', any)).called(1);
      verify(mockPrefs.setInt('settings_version', 1)).called(1);
    });

    test('should reset settings to defaults', () async {
      // Arrange
      when(mockPrefs.remove('app_settings'))
          .thenAnswer((_) async => true);
      when(mockPrefs.setInt('settings_version', any))
          .thenAnswer((_) async => true);

      // Act
      final result = await settingsService.resetToDefaults();

      // Assert
      expect(result, true);
      verify(mockPrefs.remove('app_settings')).called(1);
      verify(mockPrefs.setInt('settings_version', 1)).called(1);
    });

    test('should check if settings exist', () async {
      // Arrange
      when(mockPrefs.containsKey('app_settings')).thenReturn(true);

      // Act
      final result = await settingsService.hasSettings();

      // Assert
      expect(result, true);
      verify(mockPrefs.containsKey('app_settings')).called(1);
    });

    test('should clear all settings', () async {
      // Arrange
      when(mockPrefs.remove('app_settings'))
          .thenAnswer((_) async => true);
      when(mockPrefs.remove('settings_version'))
          .thenAnswer((_) async => true);

      // Act
      final result = await settingsService.clearSettings();

      // Assert
      expect(result, true);
      verify(mockPrefs.remove('app_settings')).called(1);
      verify(mockPrefs.remove('settings_version')).called(1);
    });

    test('should get settings version', () async {
      // Arrange
      when(mockPrefs.getInt('settings_version')).thenReturn(1);

      // Act
      final version = await settingsService.getSettingsVersion();

      // Assert
      expect(version, 1);
      verify(mockPrefs.getInt('settings_version')).called(1);
    });

    test('should export settings as JSON', () async {
      // Arrange
      const testSettings = Settings(
        themeMode: 'dark',
        languageCode: 'vi',
      );
      when(mockPrefs.getString('app_settings'))
          .thenReturn(testSettings.toJson().toString());

      // Act
      final jsonString = await settingsService.exportSettings();

      // Assert
      expect(jsonString, isNotNull);
      expect(jsonString, contains('"themeMode":"dark"'));
      expect(jsonString, contains('"languageCode":"vi"'));
    });

    test('should import settings from JSON', () async {
      // Arrange
      const testSettings = Settings(
        themeMode: 'light',
        languageCode: 'en',
      );
      final jsonString = testSettings.toJson().toString();
      when(mockPrefs.setString('app_settings', any))
          .thenAnswer((_) async => true);
      when(mockPrefs.setInt('settings_version', any))
          .thenAnswer((_) async => true);

      // Act
      final result = await settingsService.importSettings(jsonString);

      // Assert
      expect(result, true);
      verify(mockPrefs.setString('app_settings', any)).called(1);
      verify(mockPrefs.setInt('settings_version', 1)).called(1);
    });

    test('should handle invalid JSON during import', () async {
      // Arrange
      const invalidJson = 'invalid json string';

      // Act
      final result = await settingsService.importSettings(invalidJson);

      // Assert
      expect(result, false);
    });
  });
}

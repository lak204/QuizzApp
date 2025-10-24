import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/models/settings.dart';

void main() {
  group('Settings', () {
    test('should create default settings', () {
      // Act
      const settings = Settings();

      // Assert
      expect(settings.themeMode, 'system');
      expect(settings.followSystemTheme, true);
      expect(settings.languageCode, 'en');
      expect(settings.fontSize, FontSize.medium);
      expect(settings.enablePushNotifications, true);
      expect(settings.enableEmailNotifications, true);
      expect(settings.enableQuizReminders, true);
      expect(settings.allowDataSharing, false);
      expect(settings.allowAnalytics, true);
      expect(settings.allowCrashReporting, true);
      expect(settings.enableHapticFeedback, true);
      expect(settings.enableSoundEffects, true);
    });

    test('should create settings with custom values', () {
      // Act
      const settings = Settings(
        themeMode: 'dark',
        languageCode: 'vi',
        fontSize: FontSize.large,
        enablePushNotifications: false,
        allowDataSharing: true,
      );

      // Assert
      expect(settings.themeMode, 'dark');
      expect(settings.languageCode, 'vi');
      expect(settings.fontSize, FontSize.large);
      expect(settings.enablePushNotifications, false);
      expect(settings.allowDataSharing, true);
    });

    test('should copy settings with updated values', () {
      // Arrange
      const originalSettings = Settings();

      // Act
      final updatedSettings = originalSettings.copyWith(
        themeMode: 'dark',
        languageCode: 'vi',
        fontSize: FontSize.large,
      );

      // Assert
      expect(updatedSettings.themeMode, 'dark');
      expect(updatedSettings.languageCode, 'vi');
      expect(updatedSettings.fontSize, FontSize.large);
      expect(updatedSettings.followSystemTheme, true); // Should remain unchanged
      expect(updatedSettings.enablePushNotifications, true); // Should remain unchanged
    });

    test('should convert to JSON and back', () {
      // Arrange
      const originalSettings = Settings(
        themeMode: 'dark',
        languageCode: 'vi',
        fontSize: FontSize.large,
        enablePushNotifications: false,
        allowDataSharing: true,
      );

      // Act
      final json = originalSettings.toJson();
      final restoredSettings = Settings.fromJson(json);

      // Assert
      expect(restoredSettings.themeMode, originalSettings.themeMode);
      expect(restoredSettings.languageCode, originalSettings.languageCode);
      expect(restoredSettings.fontSize, originalSettings.fontSize);
      expect(restoredSettings.enablePushNotifications, originalSettings.enablePushNotifications);
      expect(restoredSettings.allowDataSharing, originalSettings.allowDataSharing);
    });

    test('should handle invalid JSON gracefully', () {
      // Arrange
      const invalidJson = <String, dynamic>{
        'themeMode': 'invalid_theme',
        'languageCode': 'invalid_lang',
        'fontSize': 'invalid_size',
      };

      // Act
      final settings = Settings.fromJson(invalidJson);

      // Assert
      expect(settings.themeMode, 'system'); // Should default to system
      expect(settings.languageCode, 'en'); // Should default to English
      expect(settings.fontSize, FontSize.medium); // Should default to medium
    });

    test('should be equal when all properties match', () {
      // Arrange
      const settings1 = Settings(
        themeMode: 'dark',
        languageCode: 'vi',
        fontSize: FontSize.large,
      );
      const settings2 = Settings(
        themeMode: 'dark',
        languageCode: 'vi',
        fontSize: FontSize.large,
      );

      // Act & Assert
      expect(settings1, equals(settings2));
      expect(settings1.hashCode, equals(settings2.hashCode));
    });

    test('should not be equal when properties differ', () {
      // Arrange
      const settings1 = Settings(themeMode: 'dark');
      const settings2 = Settings(themeMode: 'light');

      // Act & Assert
      expect(settings1, isNot(equals(settings2)));
    });

    test('should have proper string representation', () {
      // Arrange
      const settings = Settings(
        themeMode: 'dark',
        languageCode: 'vi',
      );

      // Act
      final stringRep = settings.toString();

      // Assert
      expect(stringRep, contains('themeMode: dark'));
      expect(stringRep, contains('languageCode: vi'));
    });
  });

  group('ThemeMode', () {
    test('should have correct display names', () {
      expect(ThemeMode.light.displayName, 'Light');
      expect(ThemeMode.dark.displayName, 'Dark');
      expect(ThemeMode.system.displayName, 'System');
    });

    test('should have correct descriptions', () {
      expect(ThemeMode.light.description, 'Always use light theme');
      expect(ThemeMode.dark.description, 'Always use dark theme');
      expect(ThemeMode.system.description, 'Follow system theme');
    });
  });

  group('FontSize', () {
    test('should have correct display names', () {
      expect(FontSize.small.displayName, 'Small');
      expect(FontSize.medium.displayName, 'Medium');
      expect(FontSize.large.displayName, 'Large');
    });

    test('should have correct scale factors', () {
      expect(FontSize.small.scaleFactor, 0.85);
      expect(FontSize.medium.scaleFactor, 1.0);
      expect(FontSize.large.scaleFactor, 1.15);
    });

    test('should have correct descriptions', () {
      expect(FontSize.small.description, 'Smaller text for compact display');
      expect(FontSize.medium.description, 'Standard text size');
      expect(FontSize.large.description, 'Larger text for better readability');
    });
  });
}

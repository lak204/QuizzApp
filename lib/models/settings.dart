import 'package:flutter/material.dart';

/// Settings model for managing app preferences
class Settings {
  // Theme settings
  final String themeMode; // 'light', 'dark', 'system'
  final bool followSystemTheme;
  
  // Language settings
  final String languageCode;
  
  // Font size settings
  final FontSize fontSize;
  
  // Notification settings
  final bool enablePushNotifications;
  final bool enableEmailNotifications;
  final bool enableQuizReminders;
  
  // Privacy settings
  final bool allowDataSharing;
  final bool allowAnalytics;
  final bool allowCrashReporting;
  
  // General settings
  final bool enableHapticFeedback;
  final bool enableSoundEffects;
  
  const Settings({
    this.themeMode = 'system',
    this.followSystemTheme = true,
    this.languageCode = 'en',
    this.fontSize = FontSize.medium,
    this.enablePushNotifications = true,
    this.enableEmailNotifications = true,
    this.enableQuizReminders = true,
    this.allowDataSharing = false,
    this.allowAnalytics = true,
    this.allowCrashReporting = true,
    this.enableHapticFeedback = true,
    this.enableSoundEffects = true,
  });
  
  /// Create a copy of settings with updated values
  Settings copyWith({
    String? themeMode,
    bool? followSystemTheme,
    String? languageCode,
    FontSize? fontSize,
    bool? enablePushNotifications,
    bool? enableEmailNotifications,
    bool? enableQuizReminders,
    bool? allowDataSharing,
    bool? allowAnalytics,
    bool? allowCrashReporting,
    bool? enableHapticFeedback,
    bool? enableSoundEffects,
  }) {
    return Settings(
      themeMode: themeMode ?? this.themeMode,
      followSystemTheme: followSystemTheme ?? this.followSystemTheme,
      languageCode: languageCode ?? this.languageCode,
      fontSize: fontSize ?? this.fontSize,
      enablePushNotifications: enablePushNotifications ?? this.enablePushNotifications,
      enableEmailNotifications: enableEmailNotifications ?? this.enableEmailNotifications,
      enableQuizReminders: enableQuizReminders ?? this.enableQuizReminders,
      allowDataSharing: allowDataSharing ?? this.allowDataSharing,
      allowAnalytics: allowAnalytics ?? this.allowAnalytics,
      allowCrashReporting: allowCrashReporting ?? this.allowCrashReporting,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
      enableSoundEffects: enableSoundEffects ?? this.enableSoundEffects,
    );
  }
  
  /// Convert settings to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode,
      'followSystemTheme': followSystemTheme,
      'languageCode': languageCode,
      'fontSize': fontSize.name,
      'enablePushNotifications': enablePushNotifications,
      'enableEmailNotifications': enableEmailNotifications,
      'enableQuizReminders': enableQuizReminders,
      'allowDataSharing': allowDataSharing,
      'allowAnalytics': allowAnalytics,
      'allowCrashReporting': allowCrashReporting,
      'enableHapticFeedback': enableHapticFeedback,
      'enableSoundEffects': enableSoundEffects,
    };
  }
  
  /// Create settings from JSON
  factory Settings.fromJson(Map<String, dynamic> json) {
    return Settings(
      themeMode: _parseThemeMode(json['themeMode']),
      followSystemTheme: json['followSystemTheme'] ?? true,
      languageCode: _parseLanguageCode(json['languageCode']),
      fontSize: _parseFontSize(json['fontSize']),
      enablePushNotifications: json['enablePushNotifications'] ?? true,
      enableEmailNotifications: json['enableEmailNotifications'] ?? true,
      enableQuizReminders: json['enableQuizReminders'] ?? true,
      allowDataSharing: json['allowDataSharing'] ?? false,
      allowAnalytics: json['allowAnalytics'] ?? true,
      allowCrashReporting: json['allowCrashReporting'] ?? true,
      enableHapticFeedback: json['enableHapticFeedback'] ?? true,
      enableSoundEffects: json['enableSoundEffects'] ?? true,
    );
  }
  
  /// Parse theme mode from string with fallback
  static String _parseThemeMode(dynamic value) {
    if (value is String) {
      if (['light', 'dark', 'system'].contains(value)) {
        return value;
      }
    }
    return 'system'; // Default theme mode
  }
  
  /// Parse language code with validation
  /// FORCE ENGLISH ONLY - vi_VN is not supported by flutter_localizations
  static String _parseLanguageCode(dynamic value) {
    // Always return 'en' to avoid localization issues
    return 'en'; // Force English only
  }
  
  /// Parse font size from string with fallback
  static FontSize _parseFontSize(dynamic value) {
    if (value is String) {
      try {
        return FontSize.values.firstWhere((size) => size.name == value);
      } catch (e) {
        // Invalid font size, return default
      }
    }
    return FontSize.medium;
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Settings &&
        other.themeMode == themeMode &&
        other.followSystemTheme == followSystemTheme &&
        other.languageCode == languageCode &&
        other.fontSize == fontSize &&
        other.enablePushNotifications == enablePushNotifications &&
        other.enableEmailNotifications == enableEmailNotifications &&
        other.enableQuizReminders == enableQuizReminders &&
        other.allowDataSharing == allowDataSharing &&
        other.allowAnalytics == allowAnalytics &&
        other.allowCrashReporting == allowCrashReporting &&
        other.enableHapticFeedback == enableHapticFeedback &&
        other.enableSoundEffects == enableSoundEffects;
  }
  
  @override
  int get hashCode {
    return Object.hash(
      themeMode,
      followSystemTheme,
      languageCode,
      fontSize,
      enablePushNotifications,
      enableEmailNotifications,
      enableQuizReminders,
      allowDataSharing,
      allowAnalytics,
      allowCrashReporting,
      enableHapticFeedback,
      enableSoundEffects,
    );
  }
  
  @override
  String toString() {
    return 'Settings('
        'themeMode: $themeMode, '
        'followSystemTheme: $followSystemTheme, '
        'languageCode: $languageCode, '
        'fontSize: $fontSize, '
        'enablePushNotifications: $enablePushNotifications, '
        'enableEmailNotifications: $enableEmailNotifications, '
        'enableQuizReminders: $enableQuizReminders, '
        'allowDataSharing: $allowDataSharing, '
        'allowAnalytics: $allowAnalytics, '
        'allowCrashReporting: $allowCrashReporting, '
        'enableHapticFeedback: $enableHapticFeedback, '
        'enableSoundEffects: $enableSoundEffects'
        ')';
  }
}

/// Font size enumeration
enum FontSize {
  small,
  medium,
  large,
}

/// Extension methods for ThemeMode (Flutter's built-in ThemeMode)
extension ThemeModeExtension on ThemeMode {
  String get displayName {
    switch (this) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }
  
  String get description {
    switch (this) {
      case ThemeMode.light:
        return 'Always use light theme';
      case ThemeMode.dark:
        return 'Always use dark theme';
      case ThemeMode.system:
        return 'Follow system theme';
    }
  }
}

/// Extension methods for FontSize
extension FontSizeExtension on FontSize {
  String get displayName {
    switch (this) {
      case FontSize.small:
        return 'Small';
      case FontSize.medium:
        return 'Medium';
      case FontSize.large:
        return 'Large';
    }
  }
  
  double get scaleFactor {
    switch (this) {
      case FontSize.small:
        return 0.85;
      case FontSize.medium:
        return 1.0;
      case FontSize.large:
        return 1.15;
    }
  }
  
  String get description {
    switch (this) {
      case FontSize.small:
        return 'Smaller text for compact display';
      case FontSize.medium:
        return 'Standard text size';
      case FontSize.large:
        return 'Larger text for better readability';
    }
  }
}

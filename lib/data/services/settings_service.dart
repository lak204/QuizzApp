import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_quiz_app/models/settings.dart' as settings_model;

/// Service for managing app settings persistence
class SettingsService {
  static const String _settingsKey = 'app_settings';
  static const String _settingsVersionKey = 'settings_version';
  static const int _currentSettingsVersion = 1;
  
  /// Get current settings from storage
  Future<settings_model.Settings> getSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString(_settingsKey);
      
      if (settingsJson != null) {
        final settingsMap = json.decode(settingsJson) as Map<String, dynamic>;
        final settings = settings_model.Settings.fromJson(settingsMap);
        
        // Check if settings need migration
        await _migrateSettingsIfNeeded(prefs, settings);
        
        return settings;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading settings: $e');
      }
    }
    
    // Return default settings if loading fails
    return const settings_model.Settings();
  }
  
  /// Save settings to storage
  Future<bool> saveSettings(settings_model.Settings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = json.encode(settings.toJson());
      
      final success = await prefs.setString(_settingsKey, settingsJson);
      
      if (success) {
        // Update settings version
        await prefs.setInt(_settingsVersionKey, _currentSettingsVersion);
      }
      
      return success;
    } catch (e) {
      if (kDebugMode) {
        print('Error saving settings: $e');
      }
      return false;
    }
  }
  
  /// Reset settings to defaults
  Future<bool> resetToDefaults() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_settingsKey);
      await prefs.setInt(_settingsVersionKey, _currentSettingsVersion);
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error resetting settings: $e');
      }
      return false;
    }
  }
  
  /// Check if settings exist in storage
  Future<bool> hasSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(_settingsKey);
    } catch (e) {
      if (kDebugMode) {
        print('Error checking settings existence: $e');
      }
      return false;
    }
  }
  
  /// Clear all settings data
  Future<bool> clearSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_settingsKey);
      await prefs.remove(_settingsVersionKey);
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing settings: $e');
      }
      return false;
    }
  }
  
  /// Migrate settings if needed
  Future<void> _migrateSettingsIfNeeded(SharedPreferences prefs, settings_model.Settings settings) async {
    try {
      final currentVersion = prefs.getInt(_settingsVersionKey) ?? 0;
      
      if (currentVersion < _currentSettingsVersion) {
        // Perform migration logic here if needed
        // For now, just update the version
        await prefs.setInt(_settingsVersionKey, _currentSettingsVersion);
        
        if (kDebugMode) {
          print('Settings migrated from version $currentVersion to $_currentSettingsVersion');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error during settings migration: $e');
      }
    }
  }
  
  /// Get settings version
  Future<int> getSettingsVersion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_settingsVersionKey) ?? 0;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting settings version: $e');
      }
      return 0;
    }
  }
  
  /// Export settings as JSON string
  Future<String?> exportSettings() async {
    try {
      final settings = await getSettings();
      return json.encode(settings.toJson());
    } catch (e) {
      if (kDebugMode) {
        print('Error exporting settings: $e');
      }
      return null;
    }
  }
  
  /// Import settings from JSON string
  Future<bool> importSettings(String settingsJson) async {
    try {
      final settingsMap = json.decode(settingsJson) as Map<String, dynamic>;
      final settings = settings_model.Settings.fromJson(settingsMap);
      return await saveSettings(settings);
    } catch (e) {
      if (kDebugMode) {
        print('Error importing settings: $e');
      }
      return false;
    }
  }
}

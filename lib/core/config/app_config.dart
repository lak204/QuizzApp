import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application configuration constants using environment variables
/// Provides secure access to environment variables with validation and fallbacks
class AppConfig {
  // Environment types
  static const String _development = 'development';
  static const String _staging = 'staging';
  static const String _production = 'production';
  
  // Supabase Configuration - Only required keys
  static String get supabaseUrl => _getRequiredEnv('SUPABASE_URL');
  static String get supabaseAnonKey => _getRequiredEnv('SUPABASE_ANON_KEY');
  static String get supabaseServiceRoleKey => _getEnvWithFallback('SUPABASE_SERVICE_ROLE_KEY', '');
  
  // App Configuration
  static String get appName => _getEnvWithFallback('APP_NAME', 'QuizzApp');
  static String get appVersion => _getEnvWithFallback('APP_VERSION', '1.0.0');
  static bool get debugMode => _getBoolEnv('DEBUG_MODE', kDebugMode);
  
  // Environment Configuration
  static String get environment => _getEnvWithFallback('ENVIRONMENT', _development);
  static bool get isDevelopment => environment == _development;
  static bool get isStaging => environment == _staging;
  static bool get isProduction => environment == _production;
  
  // Security Configuration
  static bool get enableSslPinning => _getBoolEnv('ENABLE_SSL_PINNING', false);
  static bool get enableCertificateValidation => _getBoolEnv('ENABLE_CERTIFICATE_VALIDATION', true);
  
  // Logging Configuration
  static String get logLevel => _getEnvWithFallback('LOG_LEVEL', isDevelopment ? 'debug' : 'info');
  static bool get enableNetworkLogging => _getBoolEnv('ENABLE_NETWORK_LOGGING', isDevelopment);
  
  // Database Configuration
  static const String localDatabaseName = 'simple_quiz_app.db';
  static const int localDatabaseVersion = 1;
  
  // Feature Flags
  static bool get enableSupabase => _getBoolEnv('ENABLE_SUPABASE', true);
  static const bool enableOfflineMode = true;
  static const bool enableSync = true;
  
  /// Get required environment variable with validation
  static String _getRequiredEnv(String key) {
    try {
      final value = dotenv.env[key];
      if (value == null || value.isEmpty) {
        throw ConfigException('Required environment variable $key is not set or empty');
      }
      return value;
    } catch (e) {
      if (e is ConfigException) rethrow;
      throw const ConfigException('Environment not initialized. Please ensure .env file exists and is loaded properly.');
    }
  }
  
  /// Get environment variable with fallback
  static String _getEnvWithFallback(String key, String fallback) {
    try {
      return dotenv.env[key] ?? fallback;
    } catch (e) {
      // If dotenv is not initialized, return fallback
      return fallback;
    }
  }
  
  /// Get boolean environment variable
  static bool _getBoolEnv(String key, bool fallback) {
    try {
      final value = dotenv.env[key];
      if (value == null) return fallback;
      return value.toLowerCase() == 'true';
    } catch (e) {
      // If dotenv is not initialized, return fallback
      return fallback;
    }
  }
  
  /// Validate that all required environment variables are set
  static bool get isConfigValid {
    try {
      // Test only required Supabase variables
      supabaseUrl;
      supabaseAnonKey;
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Get missing environment variables
  static List<String> get missingVariables {
    final missing = <String>[];
    final requiredVars = [
      'SUPABASE_URL',
      'SUPABASE_ANON_KEY',
    ];
    
    for (final varName in requiredVars) {
      try {
        _getRequiredEnv(varName);
      } catch (e) {
        missing.add(varName);
      }
    }
    
    return missing;
  }
  
  /// Get configuration summary for debugging (without sensitive data)
  static Map<String, dynamic> get configSummary {
    return {
      'appName': appName,
      'appVersion': appVersion,
      'environment': environment,
      'debugMode': debugMode,
      'isDevelopment': isDevelopment,
      'isStaging': isStaging,
      'isProduction': isProduction,
      'enableSslPinning': enableSslPinning,
      'enableCertificateValidation': enableCertificateValidation,
      'logLevel': logLevel,
      'enableNetworkLogging': enableNetworkLogging,
      'hasSupabaseUrl': supabaseUrl.isNotEmpty,
      'hasSupabaseAnonKey': supabaseAnonKey.isNotEmpty,
      'configValid': isConfigValid,
    };
  }
  
  /// Validate environment configuration and throw detailed errors
  static void validateConfig() {
    final missing = missingVariables;
    if (missing.isNotEmpty) {
      throw ConfigException(
        'Missing required environment variables: ${missing.join(', ')}\n'
        'Please check your .env file and ensure all required variables are set.\n'
        'Refer to .env.example for the required format.'
      );
    }
    
    // Additional validations
    _validateUrl('SUPABASE_URL', supabaseUrl);
    _validateEnvironment();
  }
  
  /// Validate URL format
  static void _validateUrl(String key, String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || (!uri.hasScheme || uri.scheme != 'https')) {
      throw ConfigException('Invalid URL format for $key: $url');
    }
  }
  
  /// Validate environment value
  static void _validateEnvironment() {
    final validEnvs = [_development, _staging, _production];
    if (!validEnvs.contains(environment)) {
      throw ConfigException(
        'Invalid environment value: $environment. '
        'Must be one of: ${validEnvs.join(', ')}'
      );
    }
  }
}

/// Exception thrown when configuration is invalid
class ConfigException implements Exception {
  final String message;
  const ConfigException(this.message);
  
  @override
  String toString() => 'ConfigException: $message';
}

import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Helper class to access environment variables from .env file
/// Usage: EnvConfig.supabaseUrl
class EnvConfig {
  // Supabase Configuration
  static String get supabaseUrl => 
      dotenv.get('SUPABASE_URL', fallback: '');
  
  static String get supabaseAnonKey => 
      dotenv.get('SUPABASE_ANON_KEY', fallback: '');
  
  static String get supabaseServiceRoleKey => 
      dotenv.get('SUPABASE_SERVICE_ROLE_KEY', fallback: '');

  // API Configuration
  static String get apiBaseUrl => 
      dotenv.get('API_BASE_URL', fallback: '');
  
  static String get apiKey => 
      dotenv.get('API_KEY', fallback: '');
  
  static String get apiSecret => 
      dotenv.get('API_SECRET', fallback: '');

  // App Configuration
  static String get appName => 
      dotenv.get('APP_NAME', fallback: 'QuizzApp');
  
  static String get appVersion => 
      dotenv.get('APP_VERSION', fallback: '1.0.0');
  
  static bool get isDebugMode => 
      dotenv.get('DEBUG_MODE', fallback: 'false').toLowerCase() == 'true';

  // Demo Credentials
  static String get demoEmail => 
      dotenv.get('DEMO_EMAIL', fallback: 'demo@example.com');
  
  static String get demoPassword => 
      dotenv.get('DEMO_PASSWORD', fallback: 'demo123');

  /// Check if environment is properly configured
  static bool get isConfigured {
    return supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  }

  /// Get all config as Map (for debugging)
  static Map<String, String> getAllConfig() {
    return {
      'SUPABASE_URL': supabaseUrl,
      'SUPABASE_ANON_KEY': supabaseAnonKey.isNotEmpty ? '***hidden***' : 'not set',
      'SUPABASE_SERVICE_ROLE_KEY': supabaseServiceRoleKey.isNotEmpty ? '***hidden***' : 'not set',
      'API_BASE_URL': apiBaseUrl,
      'API_KEY': apiKey.isNotEmpty ? '***hidden***' : 'not set',
      'API_SECRET': apiSecret.isNotEmpty ? '***hidden***' : 'not set',
      'APP_NAME': appName,
      'APP_VERSION': appVersion,
      'DEBUG_MODE': isDebugMode.toString(),
    };
  }
}

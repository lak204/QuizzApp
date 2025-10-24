import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:simple_quiz_app/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    setUp(() {
      // Clear any existing environment variables
      dotenv.testLoad(fileInput: '');
    });

    test('should throw ConfigException for missing required variables', () {
      expect(() => AppConfig.supabaseUrl, throwsA(isA<ConfigException>()));
      expect(() => AppConfig.supabaseAnonKey, throwsA(isA<ConfigException>()));
    });

    test('should return fallback values for optional variables', () {
      expect(AppConfig.appName, equals('QuizzApp'));
      expect(AppConfig.appVersion, equals('1.0.0'));
      expect(AppConfig.environment, equals('development'));
    });

    test('should validate configuration correctly', () {
      // Test with missing variables
      expect(AppConfig.isConfigValid, isFalse);
      expect(AppConfig.missingVariables, isNotEmpty);

      // Test with valid configuration
      dotenv.testLoad(fileInput: '''
        SUPABASE_URL=https://test.supabase.co
        SUPABASE_ANON_KEY=test_anon_key
        API_BASE_URL=https://test.api.com
      ''');

      expect(AppConfig.isConfigValid, isTrue);
      expect(AppConfig.missingVariables, isEmpty);
    });

    test('should handle boolean environment variables correctly', () {
      dotenv.testLoad(fileInput: '''
        DEBUG_MODE=true
        ENABLE_SSL_PINNING=false
        ENABLE_CERTIFICATE_VALIDATION=true
      ''');

      expect(AppConfig.debugMode, isTrue);
      expect(AppConfig.enableSslPinning, isFalse);
      expect(AppConfig.enableCertificateValidation, isTrue);
    });

    test('should detect environment types correctly', () {
      dotenv.testLoad(fileInput: 'ENVIRONMENT=production');
      expect(AppConfig.isProduction, isTrue);
      expect(AppConfig.isDevelopment, isFalse);
      expect(AppConfig.isStaging, isFalse);

      dotenv.testLoad(fileInput: 'ENVIRONMENT=staging');
      expect(AppConfig.isStaging, isTrue);
      expect(AppConfig.isDevelopment, isFalse);
      expect(AppConfig.isProduction, isFalse);

      dotenv.testLoad(fileInput: 'ENVIRONMENT=development');
      expect(AppConfig.isDevelopment, isTrue);
      expect(AppConfig.isStaging, isFalse);
      expect(AppConfig.isProduction, isFalse);
    });

    test('should provide configuration summary without sensitive data', () {
      dotenv.testLoad(fileInput: '''
        SUPABASE_URL=https://test.supabase.co
        SUPABASE_ANON_KEY=test_anon_key
        API_BASE_URL=https://test.api.com
        APP_NAME=TestApp
        ENVIRONMENT=development
      ''');

      final summary = AppConfig.configSummary;
      
      expect(summary['appName'], equals('TestApp'));
      expect(summary['environment'], equals('development'));
      expect(summary['hasSupabaseUrl'], isTrue);
      expect(summary['hasApiBaseUrl'], isTrue);
      expect(summary['configValid'], isTrue);
      
      // Ensure sensitive data is not exposed
      expect(summary.containsKey('supabaseUrl'), isFalse);
      expect(summary.containsKey('supabaseAnonKey'), isFalse);
    });

    test('should validate URL format correctly', () {
      dotenv.testLoad(fileInput: '''
        SUPABASE_URL=invalid-url
        SUPABASE_ANON_KEY=test_key
        API_BASE_URL=https://valid.api.com
      ''');

      expect(() => AppConfig.validateConfig(), throwsA(isA<ConfigException>()));
    });

    test('should validate environment values correctly', () {
      dotenv.testLoad(fileInput: '''
        SUPABASE_URL=https://test.supabase.co
        SUPABASE_ANON_KEY=test_key
        API_BASE_URL=https://test.api.com
        ENVIRONMENT=invalid
      ''');

      expect(() => AppConfig.validateConfig(), throwsA(isA<ConfigException>()));
    });

    test('should handle empty environment variables', () {
      dotenv.testLoad(fileInput: '''
        SUPABASE_URL=
        SUPABASE_ANON_KEY=test_key
        API_BASE_URL=https://test.api.com
      ''');

      expect(() => AppConfig.supabaseUrl, throwsA(isA<ConfigException>()));
    });
  });

  group('ConfigException', () {
    test('should format error message correctly', () {
      const exception = ConfigException('Test error message');
      expect(exception.toString(), equals('ConfigException: Test error message'));
    });
  });
}
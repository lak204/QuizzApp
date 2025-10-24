import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/core/config/environment_loader.dart';

void main() {
  group('EnvironmentLoader', () {
    test('should return correct environment file priority', () {
      final priority = EnvironmentLoader.getEnvironmentFilePriority('production');
      expect(priority, equals([
        '.env.production',
        '.env.local',
        '.env',
        'System Environment Variables',
      ]));
    });

    test('should return default priority when no environment specified', () {
      final priority = EnvironmentLoader.getEnvironmentFilePriority(null);
      expect(priority, equals([
        '.env.local',
        '.env',
        'System Environment Variables',
      ]));
    });

    test('should validate environment security correctly', () async {
      final securityCheck = await EnvironmentLoader.validateEnvironmentSecurity();
      
      expect(securityCheck, isA<Map<String, dynamic>>());
      expect(securityCheck.containsKey('issues'), isTrue);
      expect(securityCheck.containsKey('warnings'), isTrue);
      expect(securityCheck.containsKey('isSecure'), isTrue);
      
      expect(securityCheck['issues'], isA<List<String>>());
      expect(securityCheck['warnings'], isA<List<String>>());
      expect(securityCheck['isSecure'], isA<bool>());
    });

    test('should handle file existence check gracefully', () async {
      // Test with non-existent file
      final exists = await EnvironmentLoader.fileExists('non_existent_file.env');
      expect(exists, isFalse);
      
      // Test with existing file (if any .env file exists)
      final envExists = await EnvironmentLoader.fileExists('.env');
      expect(envExists, isA<bool>());
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/data/app_exceptions.dart';

void main() {
  group('AppExceptions', () {
    test('NetworkException should work correctly', () {
      const message = 'Network error';
      const code = 500;
      const exception = NetworkException(message, code: code);
      
      expect(exception.message, equals(message));
      expect(exception.code, equals(code));
      expect(exception.toString(), equals('AppException: $message'));
    });

    test('ServerException should work correctly', () {
      const message = 'Server error';
      const exception = ServerException(message);
      
      expect(exception.message, equals(message));
      expect(exception.code, isNull);
      expect(exception.toString(), equals('AppException: $message'));
    });

    test('DatabaseException should work correctly', () {
      const message = 'Database error';
      const code = 1001;
      const exception = DatabaseException(message, code: code);
      
      expect(exception.message, equals(message));
      expect(exception.code, equals(code));
      expect(exception.toString(), equals('AppException: $message'));
    });

    test('FileException should work correctly', () {
      const message = 'File error';
      const exception = FileException(message);
      
      expect(exception.message, equals(message));
      expect(exception.code, isNull);
      expect(exception.toString(), equals('AppException: $message'));
    });

    test('ValidationException should work correctly', () {
      const message = 'Validation error';
      const code = 400;
      const exception = ValidationException(message, code: code);
      
      expect(exception.message, equals(message));
      expect(exception.code, equals(code));
      expect(exception.toString(), equals('AppException: $message'));
    });

    test('AuthException should work correctly', () {
      const message = 'Authentication error';
      const code = 401;
      const exception = AuthException(message, code: code);
      
      expect(exception.message, equals(message));
      expect(exception.code, equals(code));
      expect(exception.toString(), equals('AppException: $message'));
    });

    test('PermissionException should work correctly', () {
      const message = 'Permission error';
      const code = 403;
      const exception = PermissionException(message, code: code);
      
      expect(exception.message, equals(message));
      expect(exception.code, equals(code));
      expect(exception.toString(), equals('AppException: $message'));
    });
  });
}

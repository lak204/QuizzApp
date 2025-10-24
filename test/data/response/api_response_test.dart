import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/data/response/api_response.dart';
import 'package:simple_quiz_app/data/response/status.dart';

void main() {
  group('ApiResponse', () {
    test('should create loading response', () {
      final response = ApiResponse<String>.loading();
      
      expect(response.status, equals(Status.loading));
      expect(response.data, isNull);
      expect(response.message, isNull);
      expect(response.errorCode, isNull);
      expect(response.isLoading, isTrue);
      expect(response.isSuccess, isFalse);
      expect(response.isError, isFalse);
      expect(response.isEmpty, isFalse);
    });

    test('should create success response', () {
      const testData = 'test data';
      final response = ApiResponse<String>.success(testData);
      
      expect(response.status, equals(Status.success));
      expect(response.data, equals(testData));
      expect(response.message, isNull);
      expect(response.errorCode, isNull);
      expect(response.isLoading, isFalse);
      expect(response.isSuccess, isTrue);
      expect(response.isError, isFalse);
      expect(response.isEmpty, isFalse);
    });

    test('should create error response', () {
      const errorMessage = 'Test error';
      const errorCode = 404;
      final response = ApiResponse<String>.error(errorMessage, errorCode: errorCode);
      
      expect(response.status, equals(Status.error));
      expect(response.data, isNull);
      expect(response.message, equals(errorMessage));
      expect(response.errorCode, equals(errorCode));
      expect(response.isLoading, isFalse);
      expect(response.isSuccess, isFalse);
      expect(response.isError, isTrue);
      expect(response.isEmpty, isFalse);
    });

    test('should create empty response', () {
      final response = ApiResponse<String>.empty();
      
      expect(response.status, equals(Status.empty));
      expect(response.data, isNull);
      expect(response.message, isNull);
      expect(response.errorCode, isNull);
      expect(response.isLoading, isFalse);
      expect(response.isSuccess, isFalse);
      expect(response.isError, isFalse);
      expect(response.isEmpty, isTrue);
    });

    test('should have correct string representation', () {
      final response = ApiResponse<String>.success('test');
      final stringRep = response.toString();
      
      expect(stringRep, contains('ApiResponse'));
      expect(stringRep, contains('status: Status.success'));
      expect(stringRep, contains('data: test'));
    });
  });
}

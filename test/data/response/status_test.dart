import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/data/response/status.dart';

void main() {
  group('Status', () {
    test('should have all required enum values', () {
      expect(Status.values.length, equals(5));
      expect(Status.values, contains(Status.loading));
      expect(Status.values, contains(Status.success));
      expect(Status.values, contains(Status.error));
      expect(Status.values, contains(Status.cancelled));
      expect(Status.values, contains(Status.empty));
    });

    test('should have correct enum values', () {
      expect(Status.loading.name, equals('loading'));
      expect(Status.success.name, equals('success'));
      expect(Status.error.name, equals('error'));
      expect(Status.cancelled.name, equals('cancelled'));
      expect(Status.empty.name, equals('empty'));
    });
  });
}

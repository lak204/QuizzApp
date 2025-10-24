import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/data/network/network_api_services.dart';
import 'package:simple_quiz_app/data/network/base_api_services.dart';

void main() {
  group('NetworkApiServices', () {
    late NetworkApiServices networkApiServices;

    setUp(() {
      networkApiServices = NetworkApiServices();
    });

    test('should have correct base URL', () {
      expect(networkApiServices.baseUrl, equals('https://api.example.com'));
    });

    test('should have Dio instance', () {
      expect(networkApiServices.dio, isNotNull);
    });

    test('should implement BaseApiServices interface', () {
      expect(networkApiServices, isA<BaseApiServices>());
    });
  });
}

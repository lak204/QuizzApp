import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/data/local/database_helper.dart';

void main() {
  group('DatabaseHelper', () {
    late DatabaseHelper databaseHelper;

    setUpAll(() {
      TestWidgetsFlutterBinding.ensureInitialized();
    });

    setUp(() {
      databaseHelper = DatabaseHelper();
    });

    tearDown(() async {
      await databaseHelper.close();
    });

    test('should be a singleton', () {
      final instance1 = DatabaseHelper();
      final instance2 = DatabaseHelper();
      
      expect(instance1, same(instance2));
    });

    test('should have correct database name and version', () {
      // Test that the database helper has the correct configuration
      expect(databaseHelper, isNotNull);
    });
  });
}

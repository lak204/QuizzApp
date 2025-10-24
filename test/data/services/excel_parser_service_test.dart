import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/data/services/excel_parser_service.dart';

void main() {
  group('ExcelParserService Tests', () {
    late ExcelParserService service;

    setUp(() {
      service = ExcelParserService();
    });

    test('should have correct required headers', () {
      expect(ExcelParserService.requiredHeaders, [
        'Question',
        'OptionA',
        'OptionB',
        'OptionC',
        'OptionD',
        'CorrectAnswer',
      ]);
    });

    test('should throw ExcelParsingException for invalid message', () {
      final exception = ExcelParsingException('Test error message');
      expect(exception.message, 'Test error message');
      expect(exception.toString(), 'ExcelParsingException: Test error message');
    });

    test('should handle file not found error', () async {
      final nonExistentFile = File('non_existent_file.xlsx');
      
      expect(
        () => service.parseExcelFile(nonExistentFile),
        throwsA(isA<ExcelParsingException>()),
      );
    });

    test('should handle empty file error', () async {
      // Create a temporary empty file
      final tempFile = File('test_empty.xlsx');
      await tempFile.writeAsBytes([]);
      
      try {
        expect(
          () => service.parseExcelFile(tempFile),
          throwsA(isA<ExcelParsingException>()),
        );
      } finally {
        // Clean up - wait a bit for file handles to be released
        await Future.delayed(const Duration(milliseconds: 100));
        if (await tempFile.exists()) {
          try {
            await tempFile.delete();
          } catch (e) {
            // Ignore cleanup errors
          }
        }
      }
    });
  });
}

import 'dart:io';
import 'package:excel/excel.dart';
import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';

/// Service for parsing Excel files and extracting quiz data
class ExcelParserService {
  /// Required column headers for Excel files
  static const List<String> requiredHeaders = [
    'Question',
    'OptionA',
    'OptionB',
    'OptionC',
    'OptionD',
    'CorrectAnswer',
  ];

  /// Optional headers (will be used if present)
  static const List<String> optionalHeaders = [
    'Explanation',
  ];

  /// Parse Excel file and extract quiz data
  /// Returns a Quiz object with all questions from the file
  Future<Quiz> parseExcelFile(File file, {String? quizTitle}) async {
    try {
      // Read the Excel file
      final bytes = await file.readAsBytes();
      final excel = Excel.decodeBytes(bytes);

      // Get the first sheet
      final sheet = excel.tables.keys.first;
      final table = excel.tables[sheet];

      if (table == null) {
        throw const ExcelParsingException('No data found in Excel file');
      }

      // Validate headers
      final headers = _extractHeaders(table);
      _validateHeaders(headers);

      // Extract questions
      final questions = _extractQuestions(table, headers);

      if (questions.isEmpty) {
        throw const ExcelParsingException('No valid questions found in Excel file');
      }

      // Create quiz with default title if not provided
      final title = quizTitle ?? _generateDefaultTitle(file.path);
      final quiz = Quiz(
        title: title,
        importedAt: DateTime.now(),
        questionCount: questions.length,
      );

      // Set quiz ID for questions (will be updated after database insertion)
      final questionsWithQuizId = questions.map((q) => q.copyWith(quizId: 0)).toList();

      return quiz.copyWith(questionCount: questionsWithQuizId.length);
    } catch (e) {
      if (e is ExcelParsingException) {
        rethrow;
      }
      throw ExcelParsingException('Failed to parse Excel file: ${e.toString()}');
    }
  }

  /// Extract headers from the first row of the table
  List<String> _extractHeaders(Sheet table) {
    if (table.rows.isEmpty) {
      throw const ExcelParsingException('Excel file is empty');
    }

    final headerRow = table.rows[0];
    return headerRow
        .map((cell) => cell?.value?.toString().trim() ?? '')
        .where((header) => header.isNotEmpty)
        .toList();
  }

  /// Validate that all required headers are present
  void _validateHeaders(List<String> headers) {
    final missingHeaders = <String>[];

    for (final requiredHeader in requiredHeaders) {
      if (!headers.any((header) => 
          header.toLowerCase() == requiredHeader.toLowerCase())) {
        missingHeaders.add(requiredHeader);
      }
    }

    if (missingHeaders.isNotEmpty) {
      throw ExcelParsingException(
        'Missing required columns: ${missingHeaders.join(', ')}\n'
        'Required columns: ${requiredHeaders.join(', ')}',
      );
    }
  }

  /// Extract questions from the table data
  List<Question> _extractQuestions(Sheet table, List<String> headers) {
    final questions = <Question>[];
    final headerMap = _createHeaderMap(headers);

    // Skip header row and process data rows
    for (int i = 1; i < table.rows.length; i++) {
      final row = table.rows[i];
      
      try {
        final question = _parseQuestionRow(row, headerMap, i + 1);
        if (question != null) {
          questions.add(question);
        }
      } catch (e) {
        // Log row-level errors but continue processing
        print('Error parsing row ${i + 1}: $e');
      }
    }

    return questions;
  }

  /// Create a map of header names to column indices
  Map<String, int> _createHeaderMap(List<String> headers) {
    final headerMap = <String, int>{};
    
    for (int i = 0; i < headers.length; i++) {
      final header = headers[i].toLowerCase();
      headerMap[header] = i;
    }
    
    return headerMap;
  }

  /// Parse a single row into a Question object
  Question? _parseQuestionRow(List<Data?> row, Map<String, int> headerMap, int rowNumber) {
    try {
      // Extract values from row
      final questionText = _getCellValue(row, headerMap['question'] ?? -1);
      final optionA = _getCellValue(row, headerMap['optiona'] ?? -1);
      final optionB = _getCellValue(row, headerMap['optionb'] ?? -1);
      final optionC = _getCellValue(row, headerMap['optionc'] ?? -1);
      final optionD = _getCellValue(row, headerMap['optiond'] ?? -1);
      final correctAnswer = _getCellValue(row, headerMap['correctanswer'] ?? -1);
      final explanation = _getCellValue(row, headerMap['explanation'] ?? -1);

      // Validate required fields
      if (questionText.isEmpty) {
        print('Row $rowNumber: Question text is empty, skipping');
        return null;
      }

      if (optionA.isEmpty || optionB.isEmpty || optionC.isEmpty || optionD.isEmpty) {
        print('Row $rowNumber: One or more options are empty, skipping');
        return null;
      }

      if (correctAnswer.isEmpty) {
        print('Row $rowNumber: Correct answer is empty, skipping');
        return null;
      }

      // Validate correct answer format
      final normalizedAnswer = correctAnswer.toUpperCase().trim();
      if (!['A', 'B', 'C', 'D'].contains(normalizedAnswer)) {
        print('Row $rowNumber: Invalid correct answer "$correctAnswer", skipping');
        return null;
      }

      return Question(
        quizId: 0, // Will be updated after database insertion
        questionText: questionText,
        optionA: optionA,
        optionB: optionB,
        optionC: optionC,
        optionD: optionD,
        correctAnswer: normalizedAnswer,
        explanation: explanation.isEmpty ? null : explanation,
      );
    } catch (e) {
      print('Row $rowNumber: Error parsing question: $e');
      return null;
    }
  }

  /// Get cell value as string, handling different data types
  String _getCellValue(List<Data?> row, int columnIndex) {
    if (columnIndex < 0 || columnIndex >= row.length) {
      return '';
    }

    final cell = row[columnIndex];
    if (cell == null) {
      return '';
    }

    final value = cell.value;
    if (value == null) {
      return '';
    }

    return value.toString().trim();
  }

  /// Generate a default title for the quiz
  String _generateDefaultTitle(String filePath) {
    final fileName = filePath.split('/').last.split('\\').last;
    final nameWithoutExtension = fileName.split('.').first;
    final timestamp = DateTime.now().toIso8601String().split('T')[0];
    return 'Imported Quiz - $nameWithoutExtension ($timestamp)';
  }
}

/// Custom exception for Excel parsing errors
class ExcelParsingException implements Exception {
  final String message;
  
  const ExcelParsingException(this.message);
  
  @override
  String toString() => 'ExcelParsingException: $message';
}

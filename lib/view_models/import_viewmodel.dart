import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:excel/excel.dart';
import 'package:simple_quiz_app/data/services/excel_parser_service.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';
import 'package:simple_quiz_app/repository/quiz_repository_impl.dart';
import 'package:simple_quiz_app/models/question.dart';

/// ViewModel for managing import screen state and file operations
class ImportViewModel extends ChangeNotifier {
  final AuthService? _authService;
  
  // File selection state
  File? _selectedFile;
  String? _selectedFileName;
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  
  // Import state
  bool _isImporting = false;
  String? _importProgress;
  int _importedQuestionCount = 0;
  bool _isPublic = true; // default public
  
  // Services
  final ExcelParserService _excelParserService = ExcelParserService();
  final QuizRepositoryImpl _quizRepository = QuizRepositoryImpl();
  
  ImportViewModel({AuthService? authService}) : _authService = authService;

  // Getters
  File? get selectedFile => _selectedFile;
  String? get selectedFileName => _selectedFileName;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get hasValidFile => _selectedFile != null && _errorMessage == null;
  bool get isImporting => _isImporting;
  String? get importProgress => _importProgress;
  int get importedQuestionCount => _importedQuestionCount;
  bool get isPublic => _isPublic;

  void setPublic(bool value) {
    _isPublic = value;
    notifyListeners();
  }

  /// Clear all messages and reset state
  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    _importProgress = null;
    _importedQuestionCount = 0;
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set importing state
  void _setImporting(bool importing) {
    _isImporting = importing;
    notifyListeners();
  }

  /// Set import progress
  void _setImportProgress(String progress) {
    _importProgress = progress;
    notifyListeners();
  }

  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    _successMessage = null;
    notifyListeners();
  }

  /// Set success message
  void _setSuccess(String message) {
    _successMessage = message;
    _errorMessage = null;
    notifyListeners();
  }

  /// Request storage permission
  Future<bool> _requestStoragePermission() async {
    try {
      final status = await Permission.storage.request();
      return status == PermissionStatus.granted;
    } catch (e) {
      debugPrint('Permission request error: $e');
      return false;
    }
  }

  /// Validate file extension
  bool _isValidExcelFile(String filePath) {
    final extension = filePath.toLowerCase();
    return extension.endsWith('.xlsx') || extension.endsWith('.xls');
  }

  /// Select Excel file using file picker
  Future<void> selectExcelFile() async {
    try {
      _setLoading(true);
      _clearMessages();

      // Request storage permission
      final hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        _setError('Storage permission is required to select files. Please grant permission in settings.');
        return;
      }

      // Open file picker
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        
        if (file.path != null) {
          final selectedFile = File(file.path!);
          
          // Validate file extension
          if (_isValidExcelFile(file.path!)) {
            _selectedFile = selectedFile;
            _selectedFileName = file.name;
            _clearMessages();
            _setSuccess('File selected successfully: ${file.name}');
          } else {
            _setError('Invalid file type. Please select an Excel file (.xlsx or .xls).');
          }
        } else {
          _setError('Unable to access selected file. Please try again.');
        }
      } else {
        // User cancelled file selection - no error message needed
        _clearMessages();
      }
    } catch (e) {
      _setError('Error selecting file: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Clear selected file
  void clearSelectedFile() {
    _selectedFile = null;
    _selectedFileName = null;
    _clearMessages();
    notifyListeners();
  }

  /// Import the selected Excel file
  Future<void> importExcelFile() async {
    if (_selectedFile == null) {
      _setError('No file selected. Please select an Excel file first.');
      return;
    }

    try {
      _setImporting(true);
      _clearMessages();
      _setImportProgress('Parsing Excel file...');

      // Parse the Excel file
      final quiz = await _excelParserService.parseExcelFile(_selectedFile!);
      
      // Get current user ID and set as creator
      final currentUserId = _authService?.currentUser?.id;
      final quizWithCreator = quiz.copyWith(
        creatorId: currentUserId,
        isPublic: _isPublic,
      );
      
      _setImportProgress('Saving quiz to database...');

      // Get questions from the parsed quiz (we need to parse again to get questions)
      final questions = await _parseQuestionsFromFile();
      
      if (questions.isEmpty) {
        _setError('No valid questions found in the Excel file.');
        return;
      }

      // Save to database with creator ID
      final savedQuiz = await _quizRepository.saveQuiz(quizWithCreator, questions);
      
      _importedQuestionCount = questions.length;
      _setImportProgress('Import completed successfully!');
      _setSuccess('Successfully imported ${questions.length} questions from "${savedQuiz.title}"');
      
    } catch (e) {
      if (e is ExcelParsingException) {
        _setError('Excel parsing error: ${e.message}');
      } else {
        _setError('Import failed: ${e.toString()}');
      }
    } finally {
      _setImporting(false);
    }
  }

  /// Parse questions from the selected file
  Future<List<Question>> _parseQuestionsFromFile() async {
    if (_selectedFile == null) return [];

    try {
      // Parse the Excel file to get questions
      final bytes = await _selectedFile!.readAsBytes();
      final excel = Excel.decodeBytes(bytes);
      final sheet = excel.tables.keys.first;
      final table = excel.tables[sheet];

      if (table == null) return [];

      // Extract headers and questions
      final headers = _extractHeaders(table);
      return _extractQuestions(table, headers);
    } catch (e) {
      debugPrint('Error parsing questions: $e');
      return [];
    }
  }

  /// Extract headers from the first row
  List<String> _extractHeaders(Sheet table) {
    if (table.rows.isEmpty) return [];
    
    final headerRow = table.rows[0];
    return headerRow
        .map((cell) => cell?.value?.toString().trim() ?? '')
        .where((header) => header.isNotEmpty)
        .toList();
  }

  /// Extract questions from the table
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
        debugPrint('Error parsing row ${i + 1}: $e');
      }
    }

    return questions;
  }

  /// Create header map
  Map<String, int> _createHeaderMap(List<String> headers) {
    final headerMap = <String, int>{};
    
    for (int i = 0; i < headers.length; i++) {
      final header = headers[i].toLowerCase();
      headerMap[header] = i;
    }
    
    return headerMap;
  }

  /// Parse a single row into a Question
  Question? _parseQuestionRow(List<Data?> row, Map<String, int> headerMap, int rowNumber) {
    try {
      final questionText = _getCellValue(row, headerMap['question'] ?? -1);
      final optionA = _getCellValue(row, headerMap['optiona'] ?? -1);
      final optionB = _getCellValue(row, headerMap['optionb'] ?? -1);
      final optionC = _getCellValue(row, headerMap['optionc'] ?? -1);
      final optionD = _getCellValue(row, headerMap['optiond'] ?? -1);
      final correctAnswer = _getCellValue(row, headerMap['correctanswer'] ?? -1);
      final explanation = _getCellValue(row, headerMap['explanation'] ?? -1);

      if (questionText.isEmpty || optionA.isEmpty || optionB.isEmpty || 
          optionC.isEmpty || optionD.isEmpty || correctAnswer.isEmpty) {
        return null;
      }

      final normalizedAnswer = correctAnswer.toUpperCase().trim();
      if (!['A', 'B', 'C', 'D'].contains(normalizedAnswer)) {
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
      debugPrint('Row $rowNumber: Error parsing question: $e');
      return null;
    }
  }

  /// Get cell value as string
  String _getCellValue(List<Data?> row, int columnIndex) {
    if (columnIndex < 0 || columnIndex >= row.length) return '';
    
    final cell = row[columnIndex];
    if (cell == null) return '';
    
    final value = cell.value;
    if (value == null) return '';
    
    return value.toString().trim();
  }

  /// Reset all state
  void reset() {
    _selectedFile = null;
    _selectedFileName = null;
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    _isImporting = false;
    _importProgress = null;
    _importedQuestionCount = 0;
    notifyListeners();
  }
}

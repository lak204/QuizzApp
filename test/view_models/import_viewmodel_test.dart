import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/view_models/import_viewmodel.dart';

void main() {
  group('ImportViewModel Tests', () {
    late ImportViewModel viewModel;

    setUp(() {
      viewModel = ImportViewModel();
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('should initialize with correct default values', () {
      expect(viewModel.selectedFile, isNull);
      expect(viewModel.selectedFileName, isNull);
      expect(viewModel.isLoading, false);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.successMessage, isNull);
      expect(viewModel.hasValidFile, false);
      expect(viewModel.isImporting, false);
      expect(viewModel.importProgress, isNull);
      expect(viewModel.importedQuestionCount, 0);
    });

    test('should clear selected file correctly', () {
      // Clear the file (should not throw)
      viewModel.clearSelectedFile();

      expect(viewModel.selectedFile, isNull);
      expect(viewModel.selectedFileName, isNull);
    });

    test('should reset all state correctly', () {
      // Reset (should not throw)
      viewModel.reset();

      expect(viewModel.selectedFile, isNull);
      expect(viewModel.selectedFileName, isNull);
      expect(viewModel.isLoading, false);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.successMessage, isNull);
      expect(viewModel.isImporting, false);
      expect(viewModel.importProgress, isNull);
      expect(viewModel.importedQuestionCount, 0);
    });

    test('should handle import with no file selected', () async {
      await viewModel.importExcelFile();

      expect(viewModel.errorMessage, 'No file selected. Please select an Excel file first.');
      expect(viewModel.isImporting, false);
    });

    test('should have correct getters', () {
      expect(viewModel.selectedFile, isNull);
      expect(viewModel.selectedFileName, isNull);
      expect(viewModel.isLoading, false);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.successMessage, isNull);
      expect(viewModel.hasValidFile, false);
      expect(viewModel.isImporting, false);
      expect(viewModel.importProgress, isNull);
      expect(viewModel.importedQuestionCount, 0);
    });
  });
}
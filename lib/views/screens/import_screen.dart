import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/view_models/import_viewmodel.dart';

/// Screen for importing quiz data from Excel files
class ImportScreen extends StatelessWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ImportScreenContent();
  }
}

/// Content widget that uses the ImportViewModel
class _ImportScreenContent extends StatelessWidget {
  const _ImportScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Quiz'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
      ),
      body: Consumer<ImportViewModel>(
        builder: (context, viewModel, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FormatInstructionsCard(),
                const SizedBox(height: 24),
                const _SampleFileCard(),
                const SizedBox(height: 24),
                // Public toggle
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          viewModel.isPublic ? Icons.public : Icons.lock,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Public quiz',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              Text(
                                viewModel.isPublic
                                    ? 'Your quiz will appear in Public Quizzes'
                                    : 'Only you can see this quiz in My Quizzes',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: viewModel.isPublic,
                          onChanged: viewModel.setPublic,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _ImportActionsCard(viewModel: viewModel),
                const SizedBox(height: 16),
                _ImportProgressIndicator(viewModel: viewModel),
                const SizedBox(height: 16),
                _StatusMessages(viewModel: viewModel),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1, // Import tab is active
        onTap: (index) {
          if (index == 0) {
            // Use pop instead of pushReplacementNamed to avoid app restart
            Navigator.pop(context);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.quiz),
            label: 'Quizzes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.upload_file),
            label: 'Import',
          ),
        ],
      ),
    );
  }
}

/// Card displaying Excel format instructions
class _FormatInstructionsCard extends StatelessWidget {
  const _FormatInstructionsCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Excel Format Requirements',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Your Excel file must follow this format (headers are case-insensitive):',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            const _ExcelFormatTable(),
            const SizedBox(height: 16),
            const Text(
              'Requirements & Rules:',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const _BulletPoint('Use the FIRST sheet in the workbook; other sheets are ignored'),
            const _BulletPoint('Row 1 must be headers: Question, OptionA, OptionB, OptionC, OptionD, CorrectAnswer'),
            const _BulletPoint('Headers are case-insensitive, extra whitespace is ignored'),
            const _BulletPoint('Each next row is one question; blank rows are skipped'),
            const _BulletPoint('All options (A–D) must be non-empty'),
            const _BulletPoint('CorrectAnswer must be exactly A, B, C, or D'),
            const _BulletPoint('Optional column: Explanation — saved with the question if present'),
            const _BulletPoint('Extra columns are ignored; merged cells and formulas are not supported'),
            const _BulletPoint('Save as .xlsx or .xls (CSV is not supported for import here)'),
            const _BulletPoint('Privacy (Public/Private) is chosen on this screen via the Public toggle — not in the Excel file'),
            const _BulletPoint(
              'Privacy (Public/Private) is chosen on this screen via the Public toggle — not in the Excel file',
            ),
          ],
        ),
      ),
    );
  }
}

/// Visual representation of Excel format as a table
class _ExcelFormatTable extends StatelessWidget {
  const _ExcelFormatTable();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Header row
          Container(
            color: Colors.grey.shade100,
            child: const Row(
              children: [
                _TableCell('A', 'Question', isHeader: true),
                _TableCell('B', 'OptionA', isHeader: true),
                _TableCell('C', 'OptionB', isHeader: true),
                _TableCell('D', 'OptionC', isHeader: true),
                _TableCell('E', 'OptionD', isHeader: true),
                _TableCell('F', 'CorrectAnswer', isHeader: true),
                _TableCell('G', 'Explanation (optional)', isHeader: true),
              ],
            ),
          ),
          // Example data row
          const Row(
            children: [
              _TableCell('1', 'What is 2+2?'),
              _TableCell('2', '3'),
              _TableCell('3', '4'),
              _TableCell('4', '5'),
              _TableCell('5', '6'),
              _TableCell('6', 'B'),
              _TableCell('7', 'Basic math'),
            ],
          ),
          // Another example row
          const Row(
            children: [
              _TableCell('2', 'What color is the sky?'),
              _TableCell('2', 'Red'),
              _TableCell('3', 'Blue'),
              _TableCell('4', 'Green'),
              _TableCell('5', 'Yellow'),
              _TableCell('6', 'B'),
              _TableCell('7', 'Rayleigh scattering'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Individual table cell widget
class _TableCell extends StatelessWidget {
  final String rowNumber;
  final String content;
  final bool isHeader;

  const _TableCell(
    this.rowNumber,
    this.content, {
    this.isHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: Colors.grey.shade300),
            bottom: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        child: Text(
          content,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
            color: isHeader ? Colors.black87 : Colors.black54,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

/// Bullet point widget for instructions
class _BulletPoint extends StatelessWidget {
  final String text;

  const _BulletPoint(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 14)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card with sample file download link
class _SampleFileCard extends StatelessWidget {
  const _SampleFileCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.download,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Sample File',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Download a sample Excel file to see the correct format:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => _launchSampleFile(context),
              icon: const Icon(Icons.download),
              label: const Text('Download Sample File'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchSampleFile(BuildContext context) async {
    // For now, we'll show a message about the sample file
    // In a real implementation, this would open the sample file
    debugPrint('Sample file location: assets/sample/sample_quiz.csv');
    
    // Show a dialog with sample file information
    // This is a placeholder until we implement actual file opening
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sample File'),
        content: const Text(
          'A sample file is available at: assets/sample/sample_quiz.xlsx\n\n'
          'Columns: Question, OptionA, OptionB, OptionC, OptionD, CorrectAnswer, (optional) Explanation.\n'
          'Visibility (Public/Private) is controlled by the Public toggle on the import screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

/// Card with import actions
class _ImportActionsCard extends StatelessWidget {
  final ImportViewModel viewModel;

  const _ImportActionsCard({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.upload_file,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Import Your File',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Select an Excel file from your device to import quiz questions.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            // File selection button
            ElevatedButton.icon(
              onPressed: viewModel.isLoading ? null : () => viewModel.selectExcelFile(),
              icon: viewModel.isLoading 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file),
              label: Text(viewModel.isLoading ? 'Selecting...' : 'Select Excel File'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
            // Selected file display
            if (viewModel.selectedFileName != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  border: Border.all(color: Colors.green.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green.shade600),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selected File:',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            viewModel.selectedFileName!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.green.shade800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => viewModel.clearSelectedFile(),
                      icon: Icon(Icons.close, color: Colors.green.shade600),
                      tooltip: 'Remove file',
                    ),
                  ],
                ),
              ),
            ],
            // Import button
            if (viewModel.hasValidFile) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: viewModel.isImporting ? null : () => viewModel.importExcelFile(),
                icon: viewModel.isImporting 
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.import_export),
                label: Text(viewModel.isImporting ? 'Importing...' : 'Import Quiz'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Widget to display status messages (success/error)
class _StatusMessages extends StatelessWidget {
  final ImportViewModel viewModel;

  const _StatusMessages({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    if (viewModel.errorMessage != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          border: Border.all(color: Colors.red.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                viewModel.errorMessage!,
                style: TextStyle(
                  color: Colors.red.shade800,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (viewModel.successMessage != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          border: Border.all(color: Colors.green.shade200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.green.shade600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                viewModel.successMessage!,
                style: TextStyle(
                  color: Colors.green.shade800,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

/// Widget to display import progress
class _ImportProgressIndicator extends StatelessWidget {
  final ImportViewModel viewModel;

  const _ImportProgressIndicator({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    if (!viewModel.isImporting && viewModel.importProgress == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.blue.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.upload, color: Colors.blue.shade600),
              const SizedBox(width: 8),
              Text(
                'Import Progress',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          if (viewModel.importProgress != null) ...[
            const SizedBox(height: 8),
            Text(
              viewModel.importProgress!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue.shade700,
              ),
            ),
          ],
          if (viewModel.isImporting) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          if (viewModel.importedQuestionCount > 0) ...[
            const SizedBox(height: 8),
            Text(
              'Imported ${viewModel.importedQuestionCount} questions',
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

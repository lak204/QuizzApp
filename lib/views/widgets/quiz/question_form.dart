import 'package:flutter/material.dart';
import 'package:simple_quiz_app/view_models/quiz/create_quiz_viewmodel.dart';

/// Widget for creating and editing individual quiz questions
class QuestionForm extends StatelessWidget {
  final int questionIndex;
  final QuestionFormData questionData;
  final Function(String) onQuestionTextChanged;
  final Function(String, String) onAnswerOptionChanged;
  final Function(String) onCorrectAnswerChanged;
  final VoidCallback? onRemove;
  final String? validationError;

  const QuestionForm({
    super.key,
    required this.questionIndex,
    required this.questionData,
    required this.onQuestionTextChanged,
    required this.onAnswerOptionChanged,
    required this.onCorrectAnswerChanged,
    this.onRemove,
    this.validationError,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Question header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${questionIndex + 1}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline),
                    color: Theme.of(context).colorScheme.error,
                    tooltip: 'Remove question',
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Question text field
            TextFormField(
              initialValue: questionData.questionText,
              decoration: InputDecoration(
                labelText: 'Question Text *',
                hintText: 'Enter your question here',
                border: const OutlineInputBorder(),
                errorText: validationError,
              ),
              maxLines: 3,
              onChanged: onQuestionTextChanged,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Question text is required';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Answer options
            Text(
              'Answer Options *',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Option A
            _buildAnswerOption(
              context,
              'A',
              questionData.optionA,
              (value) => onAnswerOptionChanged('A', value),
            ),
            
            const SizedBox(height: 8),
            
            // Option B
            _buildAnswerOption(
              context,
              'B',
              questionData.optionB,
              (value) => onAnswerOptionChanged('B', value),
            ),
            
            const SizedBox(height: 8),
            
            // Option C
            _buildAnswerOption(
              context,
              'C',
              questionData.optionC,
              (value) => onAnswerOptionChanged('C', value),
            ),
            
            const SizedBox(height: 8),
            
            // Option D
            _buildAnswerOption(
              context,
              'D',
              questionData.optionD,
              (value) => onAnswerOptionChanged('D', value),
            ),
            
            const SizedBox(height: 16),
            
            // Correct answer selection
            Text(
              'Correct Answer *',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 8),
            
            _buildCorrectAnswerSelector(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerOption(
    BuildContext context,
    String option,
    String value,
    Function(String) onChanged,
  ) {
    return TextFormField(
      initialValue: value,
      decoration: InputDecoration(
        labelText: 'Option $option',
        hintText: 'Enter option $option',
        border: const OutlineInputBorder(),
        prefixIcon: Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              option,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Option $option is required';
        }
        return null;
      },
    );
  }

  Widget _buildCorrectAnswerSelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select the correct answer:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: ['A', 'B', 'C', 'D'].map((option) {
              final isSelected = questionData.correctAnswer == option;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(option),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        onCorrectAnswerChanged(option);
                      }
                    },
                    selectedColor: Theme.of(context).colorScheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected 
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

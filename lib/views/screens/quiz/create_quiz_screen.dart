import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/view_models/quiz/create_quiz_viewmodel.dart';
import 'package:simple_quiz_app/views/widgets/quiz/question_form.dart';

/// Screen for creating quizzes manually
class CreateQuizScreen extends StatefulWidget {
  const CreateQuizScreen({super.key});

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Quiz'),
        // Ensure back button is visible
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Theme.of(context).colorScheme.onPrimary,
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        actions: [
          Consumer<CreateQuizViewModel>(
            builder: (context, viewModel, child) {
              return TextButton(
                onPressed: viewModel.isLoading ? null : _handleSave,
                child: viewModel.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Save',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              );
            },
          ),
        ],
      ),
      body: Consumer<CreateQuizViewModel>(
        builder: (context, viewModel, child) {
          return Stack(
            children: [
              _buildBody(context, viewModel),
              // Floating Add Question button - always visible at top right
              Positioned(
                top: 16,
                right: 16,
                child: ElevatedButton.icon(
                  onPressed: viewModel.isLoading ? null : () => viewModel.addQuestion(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Question'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    elevation: 6,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, CreateQuizViewModel viewModel) {
    return Column(
      children: [
        // Success/Error messages
        if (viewModel.successMessage != null || viewModel.errorMessage != null)
          _buildMessageBanner(viewModel),
        
        // Form content
        Expanded(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16.0, 70.0, 16.0, 16.0), // Top padding for floating button
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quiz metadata section
                  _buildQuizMetadataSection(viewModel),
                  
                  const SizedBox(height: 24),
                  
                  // Questions section
                  _buildQuestionsSection(viewModel),
                  
                  const SizedBox(height: 100), // Bottom padding for FAB
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBanner(CreateQuizViewModel viewModel) {
    final isSuccess = viewModel.successMessage != null;
    final message = isSuccess ? viewModel.successMessage! : viewModel.errorMessage!;
    final color = isSuccess ? Colors.green : Colors.red;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: color.shade50,
      child: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_circle_outline : Icons.error_outline,
            color: color.shade600,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color.shade800,
                fontSize: 14,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              color: color.shade600,
              size: 20,
            ),
            onPressed: () {
              if (isSuccess) {
                // Navigate back to quiz list on success
                Navigator.pop(context);
              } else {
                // Clear error message
                viewModel.clearAllData();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuizMetadataSection(CreateQuizViewModel viewModel) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quiz Information',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Title field
            TextFormField(
              controller: viewModel.titleController,
              decoration: InputDecoration(
                labelText: 'Quiz Title *',
                hintText: 'Enter quiz title',
                border: const OutlineInputBorder(),
                errorText: viewModel.validationErrors['title'],
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Quiz title is required';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Description field
            TextFormField(
              controller: viewModel.descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'Enter quiz description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            
            const SizedBox(height: 16),
            
            // Category and Difficulty row
            Row(
              children: [
                // Category dropdown
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: viewModel.selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Category *',
                      border: const OutlineInputBorder(),
                      errorText: viewModel.validationErrors['category'],
                    ),
                    items: CreateQuizViewModel.categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) => viewModel.setCategory(value),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a category';
                      }
                      return null;
                    },
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Difficulty dropdown
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: viewModel.selectedDifficulty,
                    decoration: InputDecoration(
                      labelText: 'Difficulty *',
                      border: const OutlineInputBorder(),
                      errorText: viewModel.validationErrors['difficulty'],
                    ),
                    items: CreateQuizViewModel.difficultyLevels.map((difficulty) {
                      return DropdownMenuItem(
                        value: difficulty,
                        child: Text(difficulty),
                      );
                    }).toList(),
                    onChanged: (value) => viewModel.setDifficulty(value),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a difficulty level';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Privacy Toggle
            SwitchListTile(
              title: const Text('Public Quiz'),
              subtitle: const Text('Allow everyone to see and take this quiz'),
              value: viewModel.isPublic,
              onChanged: (value) => viewModel.togglePublic(value),
              activeThumbColor: Theme.of(context).colorScheme.primary,
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            ),
            
            const SizedBox(height: 16),
            
            // Tags Input
            TextFormField(
              controller: viewModel.tagsController,
              decoration: InputDecoration(
                labelText: 'Tags (Optional)',
                hintText: 'e.g., math, science, easy',
                helperText: 'Separate tags with commas. Max 10 tags, 30 chars each',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.label),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.help_outline),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Tags Help'),
                        content: const Text(
                          'Tags help categorize your quiz:\n\n'
                          '• Separate tags with commas\n'
                          '• Use lowercase letters\n'
                          '• Max 10 tags per quiz\n'
                          '• Each tag max 30 characters\n\n'
                          'Examples: math, algebra, grade 8',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Got it'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              onChanged: (value) => viewModel.updateTagsFromText(value),
              maxLines: 2,
            ),
            
            // Display tags as chips
            if (viewModel.tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: viewModel.tags.map((tag) {
                  return Chip(
                    label: Text(tag),
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    labelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontSize: 12,
                    ),
                    deleteIcon: Icon(
                      Icons.close,
                      size: 16,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    onDeleted: () => viewModel.removeTag(tag),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionsSection(CreateQuizViewModel viewModel) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Questions (${viewModel.questionCount})',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // Remove button from here - will use floating button instead
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Questions list
            if (viewModel.questions.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text(
                    'No questions added yet. Click "Add Question" to get started.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: viewModel.questions.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return QuestionForm(
                    questionIndex: index,
                    questionData: viewModel.questions[index],
                    onQuestionTextChanged: (text) => viewModel.updateQuestionText(index, text),
                    onAnswerOptionChanged: (option, text) => viewModel.updateAnswerOption(index, option, text),
                    onCorrectAnswerChanged: (answer) => viewModel.setCorrectAnswer(index, answer),
                    onRemove: viewModel.questions.length > 1 ? () => viewModel.removeQuestion(index) : null,
                    validationError: viewModel.validationErrors['question_$index'],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  /// Handle save button press
  Future<void> _handleSave() async {
    if (_formKey.currentState?.validate() ?? false) {
      final viewModel = context.read<CreateQuizViewModel>();
      final success = await viewModel.createQuiz();
      
      if (success && mounted) {
        // Show success message briefly, then navigate back with success result
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Navigator.pop(context, true);
        }
      }
    }
  }
}

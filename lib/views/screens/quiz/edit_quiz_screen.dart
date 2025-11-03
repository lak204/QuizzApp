import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/view_models/quiz/edit_quiz_viewmodel.dart';
import 'package:simple_quiz_app/views/widgets/quiz/question_form.dart';

/// Screen for editing an existing quiz
class EditQuizScreen extends StatefulWidget {
  final int quizId;
  const EditQuizScreen({super.key, required this.quizId});

  @override
  State<EditQuizScreen> createState() => _EditQuizScreenState();
}

class _EditQuizScreenState extends State<EditQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EditQuizViewModel>().initialize();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Quiz'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Theme.of(context).colorScheme.onPrimary,
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        actions: [
          Consumer<EditQuizViewModel>(
            builder: (context, viewModel, child) {
              return TextButton(
                onPressed: viewModel.isLoading ? null : _handleSave,
                child: viewModel.isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              );
            },
          ),
        ],
      ),
      body: Consumer<EditQuizViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.questions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.errorMessage != null && viewModel.questions.isEmpty) {
            return Center(child: Text(viewModel.errorMessage!));
          }
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: viewModel.title,
                    decoration: const InputDecoration(labelText: 'Title', prefixIcon: Icon(Icons.title), filled: true),
                    onChanged: viewModel.updateTitle,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: viewModel.category,
                    decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category), filled: true),
                    onChanged: viewModel.updateCategory,
                  ),
                  // Difficulty selection removed per request
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: viewModel.isPublic,
                    onChanged: viewModel.updateIsPublic,
                    title: const Text('Public'),
                    secondary: const Icon(Icons.public),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Questions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      FilledButton.icon(onPressed: viewModel.addQuestion, icon: const Icon(Icons.add), label: const Text('Add')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: viewModel.questions.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final qdata = viewModel.questions[index];
                      return QuestionForm(
                        questionIndex: index,
                        questionData: qdata,
                        onQuestionTextChanged: (text) => viewModel.updateQuestionText(index, text),
                        onAnswerOptionChanged: (option, text) => viewModel.updateAnswerOption(index, option, text),
                        onCorrectAnswerChanged: (answer) => viewModel.setCorrectAnswer(index, answer),
                        onRemove: viewModel.questions.length > 1 ? () => viewModel.removeQuestion(index) : null,
                        validationError: null,
                      );
                    },
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState?.validate() ?? false) {
      final viewModel = context.read<EditQuizViewModel>();
      final success = await viewModel.saveEdits();
      if (success && mounted) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) Navigator.pop(context, true);
      }
    }
  }
}



import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/view_models/quiz_list_viewmodel.dart';

class SearchDetailScreen extends StatefulWidget {
  const SearchDetailScreen({super.key});

  @override
  State<SearchDetailScreen> createState() => _SearchDetailScreenState();
}

class _SearchDetailScreenState extends State<SearchDetailScreen> {
  String _search = '';
  late QuizListViewModel _viewModel;
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewModel = Provider.of<QuizListViewModel>(context, listen: false);
    // Load all quizzes initially so users can browse
    if (_viewModel.quizzes.isEmpty && !_viewModel.isLoading) {
      _viewModel.fetchQuizzes();
    }
  }

  void _onSearch() async {
    final term = _search.trim();
    if (term.isEmpty) {
      await _viewModel.fetchQuizzes();
    } else {
      await _viewModel.searchQuizzes(term);
    }
    setState(() {});
  }

  void _onChanged(String v) {
    _search = v;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _onSearch);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search input
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (v) => _onSearch(),
              decoration: InputDecoration(
                labelText: 'Enter keyword',
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_search.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear',
                        onPressed: () {
                          setState(() {
                            _search = '';
                            _controller.clear();
                          });
                          _onSearch();
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: _onSearch,
                    ),
                  ],
                ),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Consumer<QuizListViewModel>(
                builder: (context, viewModel, child) {
                  if (viewModel.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (viewModel.quizzes.isEmpty) {
                    return const Center(child: Text('No quizzes found.'));
                  }
                  return ListView.builder(
                    itemCount: viewModel.quizzes.length,
                    itemBuilder: (context, index) {
                      final quiz = viewModel.quizzes[index];
                      return Card(
                        child: ListTile(
                          title: Text(quiz.title),
                          subtitle: Text('${quiz.questionCount} questions'),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/quiz-session',
                              arguments: {'quizId': quiz.id},
                            );
                          },
                        )
                      );
                    }
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

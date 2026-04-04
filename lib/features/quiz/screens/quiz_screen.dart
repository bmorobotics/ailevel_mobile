import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/services/api_service.dart';

final _quizProvider =
    FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>(
  (ref, articleId) => ref.read(apiServiceProvider).getQuiz(articleId),
);

class QuizScreen extends ConsumerStatefulWidget {
  final String articleId;

  const QuizScreen({super.key, required this.articleId});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _currentIndex = 0;
  int? _selectedAnswer;
  bool _answered = false;
  final List<int?> _answers = [];

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
    });
  }

  void _nextQuestion(List<Map<String, dynamic>> questions) {
    _answers.add(_selectedAnswer);
    if (_currentIndex < questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _answered = false;
      });
    } else {
      _showResults(questions);
    }
  }

  void _showResults(List<Map<String, dynamic>> questions) {
    int correct = 0;
    for (var i = 0; i < questions.length; i++) {
      if (_answers[i] == questions[i]['correct_answer']) correct++;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Quiz Complete!'),
        content: Text('You got $correct out of ${questions.length} correct.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context)
              ..pop()
              ..pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(_quizProvider(widget.articleId));

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: quiz.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Could not load quiz.')),
        data: (questions) {
          if (questions.isEmpty) {
            return const Center(child: Text('No quiz available.'));
          }
          final q = questions[_currentIndex];
          final options = List<String>.from(q['options'] as List);
          final correctAnswer = q['correct_answer'] as int;

          return Column(
            children: [
              LinearProgressIndicator(
                value: (_currentIndex + 1) / questions.length,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Question ${_currentIndex + 1} of ${questions.length}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        q['question'] as String,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 24),
                      ...List.generate(options.length, (i) {
                        Color? tileColor;
                        if (_answered) {
                          if (i == correctAnswer) {
                            tileColor = Colors.green.withValues(alpha: 0.2);
                          } else if (i == _selectedAnswer) {
                            tileColor = Colors.red.withValues(alpha: 0.2);
                          }
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => _selectAnswer(i),
                            borderRadius: BorderRadius.circular(12),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: tileColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedAnswer == i
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.outline,
                                ),
                              ),
                              child: Text(options[i]),
                            ),
                          ),
                        );
                      }),
                      if (_answered) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            q['explanation'] as String,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_answered)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _nextQuestion(questions),
                      child: Text(
                        _currentIndex < questions.length - 1
                            ? 'Next Question'
                            : 'See Results',
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

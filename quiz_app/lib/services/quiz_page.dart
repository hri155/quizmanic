import 'dart:math';
import 'package:flutter/material.dart';
import 'package:quiz_app/models/question.dart';
import 'package:quiz_app/services/question_service.dart';
import 'main_ui.dart';
import 'result_page.dart';

class QuizPage extends StatefulWidget {
  final String categoryLabel;
  final String? categoryId;
  const QuizPage({super.key, required this.categoryLabel, this.categoryId});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late Future<List<Question>> _future;
  List<Question> _questions = [];
  int _index = 0;
  int _score = 0;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _future = _loadQuestions();
  }

  Future<List<Question>> _loadQuestions() async {
    List<Question> all;
    if (widget.categoryId != null) {
      // Load from new JSON storage system
      all = await QuestionService.getQuestionsByCategory(widget.categoryId!);
    } else {
      // Fallback to old system for backward compatibility
      all = await QuestionService.getAllQuestions();
      all = all.where((q) => q.category == widget.categoryLabel).toList();
    }
    
    all.shuffle(Random());
    _questions = all.take(10).toList();
    return _questions;
  }

  void _submitAnswer(int optionIndex) {
    setState(() {
      _selectedIndex = optionIndex;
    });
    final current = _questions[_index];
    final chosen = current.options[optionIndex];
    final correct = current.correctAnswer.trim();

    if (chosen.trim() == correct) {
      _score++;
    }
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      if (_index < _questions.length - 1) {
        setState(() {
          _index++;
          _selectedIndex = null;
        });
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultPage(
              category: widget.categoryLabel,
              total: _questions.length,
              score: _score,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return OrangeScaffold(
      showBack: true,
      title: widget.categoryLabel,
      child: FutureBuilder<List<Question>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
          if (snap.hasError || (snap.data ?? []).isEmpty) {
            return Center(
              child: Text(
                'No questions found.',
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            );
          }

          final q = _questions[_index];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Question ${_index + 1} of ${_questions.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    'Score: $_score',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              RoundedCardButton(
                label: q.question,
                onTap: null,
                leading: const Icon(Icons.help_outline, color: Color(0xFF444444)),
                trailing: null,
                padding: const EdgeInsets.all(20),
              ),
              const SizedBox(height: 16),

              ...List.generate(q.options.length, (i) {
                final opt = q.options[i];
                final isSelected = _selectedIndex == i;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RoundedCardButton(
                    label: opt,
                    onTap: _selectedIndex == null ? () => _submitAnswer(i) : null,
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : const Icon(Icons.radio_button_unchecked, color: Color(0xFFCCCCCC)),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

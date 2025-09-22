import 'package:flutter/material.dart';
import '../models/question.dart';
import '../models/category.dart';
import '../services/question_service.dart';
import '../services/category_service.dart';
import '../services/main_ui.dart';

class QuestionsManagePage extends StatefulWidget {
  const QuestionsManagePage({super.key});

  @override
  State<QuestionsManagePage> createState() => _QuestionsManagePageState();
}

class _QuestionsManagePageState extends State<QuestionsManagePage> {
  List<Question> _questions = [];
  List<Category> _categories = [];
  bool _isLoading = false;
  final _searchController = TextEditingController();
  Category? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final futures = await Future.wait([
        QuestionService.getAllQuestions(),
        CategoryService.getAllCategories(),
      ]);
      setState(() {
        _questions = futures[0] as List<Question>;
        _categories = futures[1] as List<Category>;
      });
    } catch (e) {
      _showErrorSnackBar('Failed to load data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _searchQuestions(String searchTerm) async {
    if (searchTerm.trim().isEmpty && _selectedCategory == null) {
      _loadData();
      return;
    }

    setState(() => _isLoading = true);
    try {
      List<Question> questions;
      if (searchTerm.trim().isNotEmpty) {
        questions = await QuestionService.searchQuestions(searchTerm);
      } else if (_selectedCategory != null) {
        questions = await QuestionService.getQuestionsByCategory(_selectedCategory!.id);
      } else {
        questions = await QuestionService.getAllQuestions();
      }
      setState(() => _questions = questions);
    } catch (e) {
      _showErrorSnackBar('Failed to search questions: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteQuestion(Question question) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Question'),
        content: const Text('Are you sure you want to delete this question?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await QuestionService.deleteQuestion(question.id);
        _showSuccessSnackBar('Question deleted successfully');
        _loadData();
      } catch (e) {
        _showErrorSnackBar('Failed to delete question: $e');
      }
    }
  }

  void _showAddEditDialog([Question? question]) {
    final isEditing = question != null;
    final questionController = TextEditingController(text: question?.question ?? '');
    final option1Controller = TextEditingController(text: question?.options.isNotEmpty == true ? question!.options[0] : '');
    final option2Controller = TextEditingController(text: (question?.options.length ?? 0) > 1 ? question!.options[1] : '');
    final option3Controller = TextEditingController(text: (question?.options.length ?? 0) > 2 ? question!.options[2] : '');
    final option4Controller = TextEditingController(text: (question?.options.length ?? 0) > 3 ? question!.options[3] : '');
    final correctAnswerController = TextEditingController(text: question?.correctAnswer ?? '');
    
    Category? selectedCategory = question != null 
        ? _categories.firstWhere((c) => c.id == question.categoryId, orElse: () => _categories.first)
        : _categories.isNotEmpty ? _categories.first : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Edit Question' : 'Add Question'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Category dropdown
                DropdownButtonFormField<Category>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() => selectedCategory = value);
                  },
                ),
                const SizedBox(height: 16),
                
                // Question text
                TextField(
                  controller: questionController,
                  decoration: const InputDecoration(
                    labelText: 'Question',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                
                // Options
                TextField(
                  controller: option1Controller,
                  decoration: const InputDecoration(
                    labelText: 'Option 1',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: option2Controller,
                  decoration: const InputDecoration(
                    labelText: 'Option 2',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: option3Controller,
                  decoration: const InputDecoration(
                    labelText: 'Option 3',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: option4Controller,
                  decoration: const InputDecoration(
                    labelText: 'Option 4',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Correct answer
                TextField(
                  controller: correctAnswerController,
                  decoration: const InputDecoration(
                    labelText: 'Correct Answer',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_validateQuestionForm(
                  questionController.text,
                  [option1Controller.text, option2Controller.text, option3Controller.text, option4Controller.text],
                  correctAnswerController.text,
                  selectedCategory,
                )) {
                  try {
                    final options = [
                      option1Controller.text.trim(),
                      option2Controller.text.trim(),
                      option3Controller.text.trim(),
                      option4Controller.text.trim(),
                    ].where((option) => option.isNotEmpty).toList();

                    if (isEditing) {
                      final updatedQuestion = question.copyWith(
                        categoryId: selectedCategory!.id,
                        category: selectedCategory!.name,
                        question: questionController.text.trim(),
                        options: options,
                        correctAnswer: correctAnswerController.text.trim(),
                      );
                      await QuestionService.updateQuestion(updatedQuestion);
                      _showSuccessSnackBar('Question updated successfully');
                    } else {
                      final newQuestion = Question(
                        id: '',
                        categoryId: selectedCategory!.id,
                        category: selectedCategory!.name,
                        question: questionController.text.trim(),
                        options: options,
                        correctAnswer: correctAnswerController.text.trim(),
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                      );
                      await QuestionService.createQuestion(newQuestion);
                      _showSuccessSnackBar('Question created successfully');
                    }
                    Navigator.pop(context);
                    _loadData();
                  } catch (e) {
                    _showErrorSnackBar('Failed to save question: $e');
                  }
                }
              },
              child: Text(isEditing ? 'Update' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }

  bool _validateQuestionForm(String question, List<String> options, String correctAnswer, Category? category) {
    if (category == null) {
      _showErrorSnackBar('Please select a category');
      return false;
    }
    if (question.trim().isEmpty) {
      _showErrorSnackBar('Question is required');
      return false;
    }
    final validOptions = options.where((option) => option.trim().isNotEmpty).toList();
    if (validOptions.length < 2) {
      _showErrorSnackBar('At least 2 options are required');
      return false;
    }
    if (correctAnswer.trim().isEmpty) {
      _showErrorSnackBar('Correct answer is required');
      return false;
    }
    if (!validOptions.contains(correctAnswer.trim())) {
      _showErrorSnackBar('Correct answer must be one of the options');
      return false;
    }
    return true;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  Widget _buildQuestionCard(Question question) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          question.question,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('Category: ${question.category}'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Options:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                ...question.options.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  final isCorrect = option == question.correctAnswer;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Text('${index + 1}. '),
                        Expanded(child: Text(option)),
                        if (isCorrect)
                          const Icon(Icons.check_circle, color: Colors.green, size: 20),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _showAddEditDialog(question),
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      label: const Text('Edit'),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () => _deleteQuestion(question),
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OrangeScaffold(
      title: 'Manage Questions',
      showBack: true,
      child: Column(
        children: [
          // Search and filter bar
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: _searchQuestions,
                  decoration: InputDecoration(
                    hintText: 'Search questions...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Category?>(
                    value: _selectedCategory,
                    hint: const Text('All Categories'),
                    items: [
                      const DropdownMenuItem<Category?>(
                        value: null,
                        child: Text('All Categories'),
                      ),
                      ..._categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category.name),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedCategory = value);
                      _searchQuestions(_searchController.text);
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Add button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _categories.isNotEmpty ? () => _showAddEditDialog() : null,
              icon: const Icon(Icons.add),
              label: const Text('Add New Question'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFFFF8A3D),
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Questions list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : _categories.isEmpty
                    ? const Center(
                        child: Text(
                          'No categories found. Please create categories first.',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : _questions.isEmpty
                        ? const Center(
                            child: Text(
                              'No questions found',
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _questions.length,
                            itemBuilder: (context, index) {
                              return _buildQuestionCard(_questions[index]);
                            },
                          ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

import 'package:flutter/material.dart';
import 'main_ui.dart';
import 'quiz_page.dart';
import 'category_service.dart';
import '../models/category.dart';

class CatagoryPicker extends StatefulWidget {
  const CatagoryPicker({super.key});

  @override
  State<CatagoryPicker> createState() => _CatagoryPickerState();
}

class _CatagoryPickerState extends State<CatagoryPicker> {
  List<Category> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await CategoryService.getAllCategories();
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading categories: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return OrangeScaffold(
      title: "Let's play quiz",
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else if (_categories.isEmpty)
            const Center(
              child: Text(
                'No categories available',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (_, i) {
                final category = _categories[i];
                return RoundedCardButton(
                  label: category.name,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizPage(
                          categoryLabel: category.name,
                          categoryId: category.id,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

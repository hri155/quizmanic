import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/question.dart';
import '../models/category.dart';
import '../models/user_profile.dart';

class JsonStorageService {
  static const String _questionsKey = 'questions_data';
  static const String _categoriesKey = 'categories_data';
  static const String _profileKey = 'user_profile_data';

  // Initialize default data
  static Future<void> initializeDefaultData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Initialize categories if not exists
    if (!prefs.containsKey(_categoriesKey)) {
      final defaultCategories = [
        Category(
          id: 'cat_1',
          name: 'Mathematics',
          description: 'Math questions covering various topics',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        Category(
          id: 'cat_2',
          name: 'English',
          description: 'English language and literature questions',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        Category(
          id: 'cat_3',
          name: 'General Knowledge',
          description: 'General knowledge and current affairs',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ];
      await _saveCategories(defaultCategories);
    }

    // Initialize questions from existing JSON files if not exists
    if (!prefs.containsKey(_questionsKey)) {
      await _loadQuestionsFromAssets();
    }
  }

  static Future<void> _loadQuestionsFromAssets() async {
    final List<Question> allQuestions = [];
    const categoryMappings = {
      'Mathematics': 'cat_1',
      'English': 'cat_2', 
      'General Knowledge': 'cat_3',
    };

    final assetPaths = {
      'Mathematics': 'lib/Questions/math.json',
      'English': 'lib/Questions/english.json',
      'General Knowledge': 'lib/Questions/general.json',
    };

    for (final entry in categoryMappings.entries) {
      final categoryName = entry.key;
      final categoryId = entry.value;
      final assetPath = assetPaths[categoryName];
      
      if (assetPath == null) continue;
      
      try {
        final raw = await rootBundle.loadString(assetPath);
        final List<dynamic> arr = jsonDecode(raw) as List<dynamic>;
        
        final questions = arr.asMap().entries.map((e) {
          final index = e.key;
          final json = e.value as Map<String, dynamic>;
          return Question(
            id: 'q_${categoryId}_$index',
            categoryId: categoryId,
            category: categoryName,
            question: json['question']?.toString() ?? '',
            options: (json['options'] as List).map((e) => e.toString()).toList(),
            correctAnswer: json['correct_answer']?.toString() ?? '',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }).toList();
        
        allQuestions.addAll(questions);
      } catch (e) {
        print('Error loading questions from $categoryName: $e');
      }
    }

    await _saveQuestions(allQuestions);
  }

  // Category operations
  static Future<List<Category>> getCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final categoriesJson = prefs.getString(_categoriesKey);
    if (categoriesJson == null) return [];
    
    final List<dynamic> categoriesList = jsonDecode(categoriesJson);
    return categoriesList.map((json) => Category.fromJson(json)).toList();
  }

  static Future<Category> createCategory(Category category) async {
    final categories = await getCategories();
    final newCategory = category.copyWith(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    categories.add(newCategory);
    await _saveCategories(categories);
    return newCategory;
  }

  static Future<Category> updateCategory(Category category) async {
    final categories = await getCategories();
    final index = categories.indexWhere((c) => c.id == category.id);
    if (index == -1) throw Exception('Category not found');
    
    categories[index] = category.copyWith(updatedAt: DateTime.now());
    await _saveCategories(categories);
    return categories[index];
  }

  static Future<void> deleteCategory(String categoryId) async {
    final categories = await getCategories();
    categories.removeWhere((c) => c.id == categoryId);
    await _saveCategories(categories);
    
    // Also delete all questions in this category
    final questions = await getQuestions();
    questions.removeWhere((q) => q.categoryId == categoryId);
    await _saveQuestions(questions);
  }

  static Future<List<Category>> searchCategories(String searchTerm) async {
    final categories = await getCategories();
    final lowerSearchTerm = searchTerm.toLowerCase();
    return categories.where((c) => 
      c.name.toLowerCase().contains(lowerSearchTerm) ||
      c.description.toLowerCase().contains(lowerSearchTerm)
    ).toList();
  }

  static Future<void> _saveCategories(List<Category> categories) async {
    final prefs = await SharedPreferences.getInstance();
    final categoriesJson = jsonEncode(categories.map((c) => c.toJson()).toList());
    await prefs.setString(_categoriesKey, categoriesJson);
  }

  // Question operations
  static Future<List<Question>> getQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final questionsJson = prefs.getString(_questionsKey);
    if (questionsJson == null) return [];
    
    final List<dynamic> questionsList = jsonDecode(questionsJson);
    return questionsList.map((json) => Question.fromJson(json)).toList();
  }

  static Future<List<Question>> getQuestionsByCategory(String categoryId) async {
    final questions = await getQuestions();
    return questions.where((q) => q.categoryId == categoryId).toList();
  }

  static Future<Question> createQuestion(Question question) async {
    final questions = await getQuestions();
    final newQuestion = question.copyWith(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    questions.add(newQuestion);
    await _saveQuestions(questions);
    return newQuestion;
  }

  static Future<Question> updateQuestion(Question question) async {
    final questions = await getQuestions();
    final index = questions.indexWhere((q) => q.id == question.id);
    if (index == -1) throw Exception('Question not found');
    
    questions[index] = question.copyWith(updatedAt: DateTime.now());
    await _saveQuestions(questions);
    return questions[index];
  }

  static Future<void> deleteQuestion(String questionId) async {
    final questions = await getQuestions();
    questions.removeWhere((q) => q.id == questionId);
    await _saveQuestions(questions);
  }

  static Future<List<Question>> searchQuestions(String searchTerm) async {
    final questions = await getQuestions();
    final lowerSearchTerm = searchTerm.toLowerCase();
    return questions.where((q) => 
      q.question.toLowerCase().contains(lowerSearchTerm) ||
      q.category.toLowerCase().contains(lowerSearchTerm)
    ).toList();
  }

  static Future<void> _saveQuestions(List<Question> questions) async {
    final prefs = await SharedPreferences.getInstance();
    final questionsJson = jsonEncode(questions.map((q) => q.toJson()).toList());
    await prefs.setString(_questionsKey, questionsJson);
  }

  // Profile operations
  static Future<UserProfile?> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString(_profileKey);
    if (profileJson == null) return null;
    
    final profileData = jsonDecode(profileJson);
    return UserProfile.fromJson(profileData);
  }

  static Future<UserProfile> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = jsonEncode(profile.toJson());
    await prefs.setString(_profileKey, profileJson);
    return profile;
  }

  // Image storage (local file system)
  static Future<String?> saveImageLocally(String imagePath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final localPath = '${directory.path}/$fileName';
      
      final originalFile = File(imagePath);
      await originalFile.copy(localPath);
      
      return localPath;
    } catch (e) {
      print('Error saving image locally: $e');
      return null;
    }
  }
}

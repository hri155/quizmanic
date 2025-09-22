import '../models/question.dart';
import 'json_storage_service.dart';

class QuestionService {
  // Create a new question
  static Future<Question> createQuestion(Question question) async {
    try {
      return await JsonStorageService.createQuestion(question);
    } catch (e) {
      throw Exception('Failed to create question: $e');
    }
  }

  // Get all questions
  static Future<List<Question>> getAllQuestions() async {
    try {
      return await JsonStorageService.getQuestions();
    } catch (e) {
      throw Exception('Failed to fetch questions: $e');
    }
  }

  // Get questions by category
  static Future<List<Question>> getQuestionsByCategory(String categoryId) async {
    try {
      return await JsonStorageService.getQuestionsByCategory(categoryId);
    } catch (e) {
      throw Exception('Failed to fetch questions by category: $e');
    }
  }

  // Update a question
  static Future<Question> updateQuestion(Question question) async {
    try {
      return await JsonStorageService.updateQuestion(question);
    } catch (e) {
      throw Exception('Failed to update question: $e');
    }
  }

  // Delete a question
  static Future<void> deleteQuestion(String questionId) async {
    try {
      await JsonStorageService.deleteQuestion(questionId);
    } catch (e) {
      throw Exception('Failed to delete question: $e');
    }
  }

  // Search questions
  static Future<List<Question>> searchQuestions(String searchTerm) async {
    try {
      return await JsonStorageService.searchQuestions(searchTerm);
    } catch (e) {
      throw Exception('Failed to search questions: $e');
    }
  }
}

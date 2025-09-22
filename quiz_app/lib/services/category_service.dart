import '../models/category.dart';
import 'json_storage_service.dart';

class CategoryService {
  // Create a new category
  static Future<Category> createCategory(Category category) async {
    try {
      return await JsonStorageService.createCategory(category);
    } catch (e) {
      throw Exception('Failed to create category: $e');
    }
  }

  // Get all categories
  static Future<List<Category>> getAllCategories() async {
    try {
      return await JsonStorageService.getCategories();
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  // Get category by ID
  static Future<Category?> getCategoryById(String categoryId) async {
    try {
      final categories = await JsonStorageService.getCategories();
      return categories.firstWhere(
        (c) => c.id == categoryId,
        orElse: () => throw Exception('Category not found'),
      );
    } catch (e) {
      return null;
    }
  }

  // Update a category
  static Future<Category> updateCategory(Category category) async {
    try {
      return await JsonStorageService.updateCategory(category);
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  // Delete a category
  static Future<void> deleteCategory(String categoryId) async {
    try {
      await JsonStorageService.deleteCategory(categoryId);
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }

  // Search categories
  static Future<List<Category>> searchCategories(String searchTerm) async {
    try {
      return await JsonStorageService.searchCategories(searchTerm);
    } catch (e) {
      throw Exception('Failed to search categories: $e');
    }
  }
}

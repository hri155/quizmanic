import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/question.dart';

const Map<String, String> kCategoryAsset = {
  'Mathematics': 'lib/Questions/math.json',
  'English': 'lib/Questions/english.json',
  'General Knowledge': 'lib/Questions/general.json',
};

class QuestionLoader {
  static Future<List<Question>> loadByCategory(String categoryLabel) async {
    final asset = kCategoryAsset[categoryLabel];
    if (asset == null) {
      throw Exception('Unknown category: $categoryLabel');
    }

    final raw = await rootBundle.loadString(asset);
    final List<dynamic> arr = jsonDecode(raw) as List<dynamic>;
    final list = arr.map((e) {
      final json = e as Map<String, dynamic>;
      // Add default values for new fields to maintain compatibility
      return Question.fromJson({
        ...json,
        'id': json['id'] ?? 'local_${DateTime.now().millisecondsSinceEpoch}',
        'category_id': json['category_id'] ?? 'local_category',
        'created_at': json['created_at'] ?? DateTime.now().toIso8601String(),
        'updated_at': json['updated_at'] ?? DateTime.now().toIso8601String(),
      });
    }).toList();
    return list;
  }
}

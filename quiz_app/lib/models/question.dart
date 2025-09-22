class Question {
  final String id;
  final String categoryId;
  final String category;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final DateTime createdAt;
  final DateTime updatedAt;

  Question({
    required this.id,
    required this.categoryId,
    required this.category,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final opts = (json['options'] as List).map((e) => e.toString()).toList();
    return Question(
      id: json['id']?.toString() ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'general',
      question: json['question']?.toString() ?? '',
      options: opts,
      correctAnswer: json['correct_answer']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'category': category,
      'question': question,
      'options': options,
      'correct_answer': correctAnswer,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Question copyWith({
    String? id,
    String? categoryId,
    String? category,
    String? question,
    List<String>? options,
    String? correctAnswer,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Question(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

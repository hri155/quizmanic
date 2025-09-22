class UserProfile {
  final String id;
  final String name;
  final String studentId;
  final String section;
  final String batch;
  final String? photoUrl;

  UserProfile({
    required this.id,
    required this.name,
    required this.studentId,
    required this.section,
    required this.batch,
    this.photoUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      section: json['section']?.toString() ?? '',
      batch: json['batch']?.toString() ?? '',
      photoUrl: json['photo_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'student_id': studentId,
      'section': section,
      'batch': batch,
      'photo_url': photoUrl,
    };
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? studentId,
    String? section,
    String? batch,
    String? photoUrl,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      studentId: studentId ?? this.studentId,
      section: section ?? this.section,
      batch: batch ?? this.batch,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

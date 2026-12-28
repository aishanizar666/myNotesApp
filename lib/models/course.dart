class Course {
  final String id;
  final String name;
  final String code;
  final String instructor;
  final String description;
  final int color;

  Course({
    required this.id,
    required this.name,
    required this.code,
    required this.instructor,
    required this.description,
    required this.color,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      name: json['name'],
      code: json['code'] ?? '',
      instructor: json['instructor'] ?? '',
      description: json['description'] ?? '',
      color: json['color'] ?? 0xFF2196F3,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'instructor': instructor,
    'description': description,
    'color': color,
  };
}

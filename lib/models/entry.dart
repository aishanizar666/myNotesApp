import 'entry_type.dart';

class Entry {
  final String id;
  final String courseId;
  final String title;
  final String content;
  final EntryType type;
  final DateTime createdAt;
  final DateTime? eventDate;
  bool isBookmarked;

  Entry({
    required this.id,
    required this.courseId,
    required this.title,
    required this.content,
    required this.type,
    required this.createdAt,
    this.eventDate,
    this.isBookmarked = false,
  });
}

enum EntryType {
  lectureNote,
  importantDate,
  announcement,
  resource,
  generalNote,
}

String entryTypeName(EntryType type) {
  switch (type) {
    case EntryType.lectureNote:
      return 'Lecture note';
    case EntryType.importantDate:
      return 'Important date';
    case EntryType.announcement:
      return 'Announcement';
    case EntryType.resource:
      return 'Resource';
    case EntryType.generalNote:
      return 'General note';
  }
}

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

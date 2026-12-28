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
  final bool isBookmarked;
  final String? attachmentPath;

  Entry({
    required this.id,
    required this.courseId,
    required this.title,
    required this.content,
    required this.type,
    required this.createdAt,
    this.eventDate,
    this.attachmentPath,
    this.isBookmarked = false,
  });

  factory Entry.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    return Entry(
      id: json['id'],
      courseId: json['course_id'],
      title: json['title'],
      content: json['content'],
      type: EntryType.values.firstWhere(
        (type) => type.name == category || entryTypeName(type) == category,
        orElse: () => EntryType.generalNote,
      ),
      createdAt: DateTime.parse(json['created_at']).toLocal(),
      eventDate: json['event_date'] == null
          ? null
          : DateTime.parse(json['event_date']),
      isBookmarked: json['is_bookmarked'] ?? false,
      attachmentPath: json['attachment_path'],
    );
  }

  Entry withAttachment(String? path) => Entry(
    id: id,
    courseId: courseId,
    title: title,
    content: content,
    type: type,
    createdAt: createdAt,
    eventDate: eventDate,
    isBookmarked: isBookmarked,
    attachmentPath: path,
  );

  Map<String, dynamic> toJson() => {
    'attachment_path': attachmentPath,
    'title': title,
    'content': content,
    'category': type.name,
    'event_date': eventDate?.toIso8601String().split('T').first,
    'is_bookmarked': isBookmarked,
  };
}

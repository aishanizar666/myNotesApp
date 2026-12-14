enum EntryType { lectureNote, importantDate, announcement, resource, generalNote }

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

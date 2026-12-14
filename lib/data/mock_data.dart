import '../models/course.dart';
import '../models/entry.dart';

// Sample data for phase 1 (no database yet).

List<Course> mockCourses() {
  return [
    Course(
      id: 'c1',
      name: 'Mobile Application Development',
      code: '4310',
      instructor: 'Dr. mohammed jabary',
      description: 'Flutter and Dart',
      color: 0xFF2196F3,
    ),
    Course(
      id: 'c2',
      name: 'Object Oriented Programming',
      code: '2210',
      instructor: 'Dr. Khalid',
      description: 'Classes and inheritance in Java',
      color: 0xFF4CAF50,
    ),
  ];
}

List<Entry> mockEntries() {
  DateTime now = DateTime.now();
  return [
    Entry(
      id: 'e1',
      courseId: 'c1',
      title: 'Introduction to StatefulWidget',
      content: 'A StatefulWidget has a State object. We call setState() to rebuild the UI.',
      type: EntryType.lectureNote,
      createdAt: now.subtract(const Duration(days: 6)),
      isBookmarked: true,
    ),
    Entry(
      id: 'e2',
      courseId: 'c1',
      title: 'Navigation',
      content: 'Navigator.push opens a new page and Navigator.pop goes back.',
      type: EntryType.lectureNote,
      createdAt: now.subtract(const Duration(days: 2)),
    ),
    Entry(
      id: 'e3',
      courseId: 'c1',
      title: 'Phase 1 project submission',
      content: 'Submit the Flutter app and the source code.',
      type: EntryType.importantDate,
      createdAt: now.subtract(const Duration(days: 5)),
      eventDate: now.add(const Duration(days: 4)),
      isBookmarked: true,
    ),
    Entry(
      id: 'e4',
      courseId: 'c1',
      title: 'Next lecture will be online',
      content: 'The instructor said next lecture will be on Zoom.',
      type: EntryType.announcement,
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    Entry(
      id: 'e5',
      courseId: 'c1',
      title: 'Flutter documentation',
      content: 'https://docs.flutter.dev',
      type: EntryType.resource,
      createdAt: now.subtract(const Duration(days: 10)),
    ),
    Entry(
      id: 'e6',
      courseId: 'c2',
      title: 'Inheritance',
      content: 'A subclass extends a superclass. We use super() to call the parent constructor.',
      type: EntryType.lectureNote,
      createdAt: now.subtract(const Duration(days: 8)),
    ),
    Entry(
      id: 'e7',
      courseId: 'c2',
      title: 'OOP project submission',
      content: 'Library management system in groups of two.',
      type: EntryType.importantDate,
      createdAt: now.subtract(const Duration(days: 9)),
      eventDate: now.add(const Duration(days: 9)),
    ),
    Entry(
      id: 'e8',
      courseId: 'c2',
      title: 'Questions to ask the instructor',
      content: 'What is the difference between abstract class and interface?',
      type: EntryType.generalNote,
      createdAt: now.subtract(const Duration(days: 3)),
    ),
  ];
}

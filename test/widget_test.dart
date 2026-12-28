import 'dart:typed_data';

import 'package:my_notes/models/note_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:my_notes/data/mock_data.dart';
import 'package:my_notes/data/notebook_repository.dart';
import 'package:my_notes/models/course.dart';
import 'package:my_notes/helpers.dart';
import 'package:my_notes/main.dart';
import 'package:my_notes/models/entry.dart';
import 'package:my_notes/providers/notebook_provider.dart';
import 'package:my_notes/providers/user_provider.dart';

class TestRepository extends NotebookRepository {
  @override
  Future<List<Course>> getCourses() async => mockCourses();
  @override
  Future<List<Entry>> getEntries() async => mockEntries();

  final removed = <String>[];
  @override
  Future<String> uploadImage(String courseId, NoteImage image) async =>
      'user/$courseId/new.png';
  @override
  Future<void> removeImages(List<String> paths) async => removed.addAll(paths);

  bool failBookmark = false;

  @override
  Future<Entry> addEntry(Entry entry) async => Entry.fromJson({
    ...entry.toJson(),
    'id': 'note-id',
    'course_id': entry.courseId,
    'created_at': '2026-12-01T22:10:00Z',
  });

  @override
  Future<Entry> updateEntry(Entry entry) async => entry;

  @override
  Future<Entry> toggleBookmark(Entry entry) async {
    if (failBookmark) throw StateError('Offline');
    return Entry.fromJson({
      ...entry.toJson(),
      'id': entry.id,
      'course_id': entry.courseId,
      'created_at': entry.createdAt.toIso8601String(),
      'is_bookmarked': !entry.isBookmarked,
    });
  }

  @override
  Future<void> deleteEntry(String entryId) async {
    if (entryId != 'note-id') throw StateError('Not found');
  }

  @override
  Future<Course> addCourse(Course course) async =>
      Course.fromJson({...course.toJson(), 'id': 'server-id'});
  @override
  Future<Course> updateCourse(Course course) async => course;
  @override
  Future<void> deleteCourse(String courseId) async {
    if (courseId != 'server-id') throw StateError('Delete failed');
  }
}

class TestUserProvider extends UserProvider {
  @override
  Future<void> logout() async {
    userId = null;
    notifyListeners();
  }

  @override
  Future<void> login(String email, String password) async {
    if (email == 'sara@example.com' && password == '123456') {
      userId = 'test';
      this.email = email;
      notifyListeners();
    }
  }
}

Widget buildApp() {
  return ChangeNotifierProvider<UserProvider>(
    create: (_) => TestUserProvider(),
    child: MyApp(repository: TestRepository()),
  );
}

void main() {
  testWidgets(
    'an existing session opens courses and sign-out returns to login',
    (tester) async {
      final user = TestUserProvider()..userId = 'existing';
      await tester.pumpWidget(
        ChangeNotifierProvider<UserProvider>.value(
          value: user,
          child: MyApp(repository: TestRepository()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('My Courses'), findsOneWidget);
      await user.logout();
      await tester.pumpAndSettle();
      expect(find.text('Create an account'), findsOneWidget);
      expect(find.text('My Courses'), findsNothing);
    },
  );

  test(
    'course CRUD uses saved ID and preserves data on failed delete',
    () async {
      final notebook = NotebookProvider(repository: TestRepository());
      await notebook.loadData();
      final original = notebook.courses.first;
      await expectLater(notebook.deleteCourse(original.id), throwsStateError);
      expect(notebook.getCourse(original.id), original);
      expect(original.toJson(), isNot(contains('id')));
      await notebook.addCourse(original);
      final saved = notebook.getCourse('server-id')!;
      expect(saved.color, original.color);
      await notebook.updateCourse(
        Course.fromJson({
          ...saved.toJson(),
          'id': saved.id,
          'name': 'Updated',
          'code': null,
        }),
      );
      expect(notebook.getCourse(saved.id)!.name, 'Updated');
      expect(notebook.getCourse(saved.id)!.code, '');
      await notebook.deleteCourse(saved.id);
      expect(notebook.getCourse(saved.id), isNull);
    },
  );

  test('note dates and categories round trip without timezone shifts', () {
    for (final type in EntryType.values) {
      final entry = Entry.fromJson({
        'id': '1',
        'course_id': 'c1',
        'title': 'A',
        'content': 'B',
        'category': type.name,
        'created_at': '2026-12-01T22:10:00Z',
        'event_date': '2027-01-02',
        'attachment_path': 'image.jpg',
      });
      expect(entry.type, type);
      expect(entry.toJson()['event_date'], '2027-01-02');
      expect(entry.toJson()['category'], type.name);
      expect(entry.attachmentPath, 'image.jpg');
      expect(entry.toJson()['attachment_path'], 'image.jpg');
    }
  });

  test('entry CRUD, important dates and bookmark failure', () async {
    final repository = TestRepository();
    final notebook = NotebookProvider(repository: repository);
    await notebook.loadData();
    final date = DateTime(2027, 1, 2);
    await notebook.addEntry(
      Entry(
        id: '',
        courseId: 'c1',
        title: 'Deadline',
        content: 'Submit',
        type: EntryType.importantDate,
        createdAt: DateTime.now(),
        eventDate: date,
      ),
    );
    final saved = notebook.getEntry('note-id')!;
    expect(notebook.importantDates(), contains(saved));
    repository.failBookmark = true;
    await expectLater(notebook.toggleBookmark(saved), throwsStateError);
    expect(notebook.savingBookmark(saved.id), isFalse);
    expect(notebook.getEntry(saved.id)!.isBookmarked, isFalse);
    repository.failBookmark = false;
    await notebook.toggleBookmark(saved);
    expect(
      notebook
          .searchEntries('c1', 'Deadline', EntryType.importantDate, true)
          .single
          .id,
      saved.id,
    );
    await notebook.updateEntry(
      Entry(
        id: saved.id,
        courseId: 'c1',
        title: 'Changed',
        content: 'Submit',
        type: EntryType.generalNote,
        createdAt: saved.createdAt,
      ),
    );
    expect(notebook.getEntry(saved.id)!.toJson()['event_date'], isNull);
    expect(notebook.importantDates().any((e) => e.id == saved.id), isFalse);
    await notebook.deleteEntry(saved.id);
    expect(notebook.getEntry(saved.id), isNull);
  });

  test(
    'attachment upload, preservation, replacement, removal and deletion',
    () async {
      final repo = TestRepository();
      final notebook = NotebookProvider(repository: repo);
      await notebook.loadData();
      final bytes = Uint8List.fromList([
        137,
        80,
        78,
        71,
        13,
        10,
        26,
        10,
        0,
        0,
        0,
        13,
      ]);
      final image = NoteImage(bytes);
      expect(() => NoteImage(Uint8List(10)), throwsFormatException);
      expect(
        () => NoteImage(Uint8List(NoteImage.maxBytes + 1)),
        throwsFormatException,
      );
      final entry = notebook.entries.first.withAttachment('old.png');
      await notebook.updateEntry(entry);
      await notebook.saveEntry(entry, null);
      expect(repo.removed, isEmpty);
      await notebook.saveEntry(entry, image);
      expect(repo.removed, ['old.png']);
      final saved = notebook.getEntry(entry.id)!;
      expect(saved.attachmentPath, 'user/${entry.courseId}/new.png');
      await notebook.saveEntry(saved.withAttachment(null), null);
      expect(repo.removed.last, saved.attachmentPath);
      expect(notebook.getEntry(entry.id)!.attachmentPath, isNull);
      await notebook.saveEntry(
        Entry(
          id: '',
          courseId: 'c1',
          title: 'Photo',
          content: 'Test',
          type: EntryType.generalNote,
          createdAt: DateTime.now(),
        ),
        image,
      );
      expect(notebook.getEntry('note-id')!.attachmentPath, 'user/c1/new.png');
      await notebook.deleteEntry('note-id');
      expect(repo.removed.length, 3);
    },
  );

  test('email and password validation', () {
    expect(validateEmail('abc'), isNotNull);
    expect(validateEmail('a@b.com'), isNull);
    expect(validatePassword('123'), isNotNull);
    expect(validatePassword('123456'), isNull);
  });

  test('search, filter and important dates', () async {
    NotebookProvider notebook = NotebookProvider(repository: TestRepository());
    await notebook.loadData();

    expect(notebook.searchEntries('c1', 'setstate', null, false).length, 1);
    expect(
      notebook.searchEntries('c1', '', EntryType.lectureNote, true).length,
      1,
    );

    final dates = notebook.importantDates();
    for (int i = 1; i < dates.length; i++) {
      expect(dates[i - 1].eventDate!.isAfter(dates[i].eventDate!), false);
    }
  });

  testWidgets('open registration, check passwords and return to login', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(4));
    await tester.enterText(find.byType(TextFormField).at(2), '123456');
    await tester.enterText(find.byType(TextFormField).at(3), '123457');
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);
    final back = find.text('Already have an account? Log in');
    await tester.ensureVisible(back);
    await tester.pumpAndSettle();
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
  });

  testWidgets('empty login shows errors', (tester) async {
    await tester.pumpWidget(buildApp());
    expect(find.text('Create an account'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('valid login opens My Courses', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'sara@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('My Courses'), findsOneWidget);
    expect(find.text('Mobile Application Development'), findsOneWidget);
  });
}

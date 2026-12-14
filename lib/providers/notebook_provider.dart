import 'package:flutter/material.dart';

import '../models/course.dart';
import '../models/entry.dart';
import '../models/entry_type.dart';
import '../repositories/notebook_repository.dart';

// Shared data for all screens: courses and entries.
// When something changes we call notifyListeners() and
// every Consumer<NotebookProvider> rebuilds.
class NotebookProvider extends ChangeNotifier {
  final NotebookRepository repository = NotebookRepository();

  List<Course> courses = [];
  List<Entry> entries = [];
  bool loaded = false;

  Future<void> loadData() async {
    if (loaded) return;
    courses = await repository.getCourses();
    entries = await repository.getEntries();
    loaded = true;
    notifyListeners();
  }

  Course? getCourse(String id) {
    for (Course c in courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  Entry? getEntry(String id) {
    for (Entry e in entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  List<Entry> entriesOfCourse(String courseId) {
    return entries.where((e) => e.courseId == courseId).toList();
  }

  // Search by title or content, filter by type and bookmark.
  List<Entry> searchEntries(String courseId, String text, EntryType? type, bool onlyBookmarked) {
    List<Entry> result = entriesOfCourse(courseId);
    if (text.isNotEmpty) {
      String q = text.toLowerCase();
      result = result
          .where((e) => e.title.toLowerCase().contains(q) || e.content.toLowerCase().contains(q))
          .toList();
    }
    if (type != null) {
      result = result.where((e) => e.type == type).toList();
    }
    if (onlyBookmarked) {
      result = result.where((e) => e.isBookmarked).toList();
    }
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  // Entries that have an event date, from all courses, sorted by date.
  List<Entry> importantDates() {
    List<Entry> result = entries.where((e) => e.eventDate != null).toList();
    result.sort((a, b) => a.eventDate!.compareTo(b.eventDate!));
    return result;
  }

  Future<void> addCourse(Course course) async {
    await repository.addCourse(course);
    courses.add(course);
    notifyListeners();
  }

  Future<void> updateCourse(Course course) async {
    await repository.updateCourse(course);
    int index = courses.indexWhere((c) => c.id == course.id);
    courses[index] = course;
    notifyListeners();
  }

  Future<void> deleteCourse(String courseId) async {
    await repository.deleteCourse(courseId);
    courses.removeWhere((c) => c.id == courseId);
    entries.removeWhere((e) => e.courseId == courseId);
    notifyListeners();
  }

  Future<void> addEntry(Entry entry) async {
    await repository.addEntry(entry);
    entries.add(entry);
    notifyListeners();
  }

  Future<void> updateEntry(Entry entry) async {
    await repository.updateEntry(entry);
    int index = entries.indexWhere((e) => e.id == entry.id);
    entries[index] = entry;
    notifyListeners();
  }

  Future<void> deleteEntry(String entryId) async {
    await repository.deleteEntry(entryId);
    entries.removeWhere((e) => e.id == entryId);
    notifyListeners();
  }

  Future<void> toggleBookmark(Entry entry) async {
    entry.isBookmarked = !entry.isBookmarked;
    notifyListeners();
    await repository.updateEntry(entry);
  }

  void clear() {
    courses = [];
    entries = [];
    loaded = false;
  }
}

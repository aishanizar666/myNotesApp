import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../models/note_image.dart';

import 'package:flutter/material.dart';

import '../models/course.dart';
import '../models/entry.dart';
import '../data/notebook_repository.dart';

class NotebookProvider extends ChangeNotifier {
  final NotebookRepository repository;
  NotebookProvider({NotebookRepository? repository})
    : repository = repository ?? NotebookRepository();

  bool _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  List<Course> courses = [];
  List<Entry> entries = [];
  bool loaded = false;

  Future<void> loadData() async {
    if (loaded) return;
    final savedCourses = await repository.getCourses();
    if (_disposed) return;
    final savedEntries = await repository.getEntries();
    courses = savedCourses;
    entries = savedEntries;
    if (_disposed) return;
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

  List<Entry> searchEntries(
    String courseId,
    String text,
    EntryType? type,
    bool onlyBookmarked,
  ) {
    List<Entry> result = entriesOfCourse(courseId);
    if (text.isNotEmpty) {
      String q = text.toLowerCase();
      result = result
          .where(
            (e) =>
                e.title.toLowerCase().contains(q) ||
                e.content.toLowerCase().contains(q),
          )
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

  List<Entry> importantDates() {
    List<Entry> result = entries.where((e) => e.eventDate != null).toList();
    result.sort((a, b) => a.eventDate!.compareTo(b.eventDate!));
    return result;
  }

  Future<void> addCourse(Course course) async {
    final saved = await repository.addCourse(course);
    if (_disposed) return;
    courses.add(saved);
    notifyListeners();
  }

  Future<void> updateCourse(Course course) async {
    final saved = await repository.updateCourse(course);
    if (_disposed) return;
    int index = courses.indexWhere((c) => c.id == course.id);
    courses[index] = saved;
    notifyListeners();
  }

  Future<void> deleteCourse(String courseId) async {
    final paths = entriesOfCourse(courseId)
        .map((e) => e.attachmentPath)
        .whereType<String>()
        .toList();
    await repository.deleteCourse(courseId);
    await _cleanImages(paths);
    if (_disposed) return;
    courses.removeWhere((c) => c.id == courseId);
    entries.removeWhere((e) => e.courseId == courseId);
    notifyListeners();
  }

  Future<Uint8List> downloadImage(String path) =>
      repository.downloadImage(path);

  Future<void> _cleanImages(List<String> paths) async {
    if (paths.isEmpty) return;
    try {
      await repository.removeImages(paths);
    } catch (error) {
      // The database change already succeeded. Don't retry the note write.
      debugPrint('Image cleanup failed: ${error.runtimeType}');
    }
  }

  Future<void> saveEntry(Entry entry, NoteImage? image) async {
    final previous = getEntry(entry.id)?.attachmentPath;
    final uploaded = image == null
        ? null
        : await repository.uploadImage(entry.courseId, image);
    final value = uploaded == null ? entry : entry.withAttachment(uploaded);
    try {
      if (value.id.isEmpty) {
        await addEntry(value);
      } else {
        await updateEntry(value);
      }
    } on PostgrestException {
      if (uploaded != null) await _cleanImages([uploaded]);
      rethrow;
    }
    if (previous != null && previous != value.attachmentPath) {
      await _cleanImages([previous]);
    }
  }

  Future<void> addEntry(Entry entry) async {
    final saved = await repository.addEntry(entry);
    if (_disposed || getCourse(saved.courseId) == null) return;
    entries.add(saved);
    notifyListeners();
  }

  void _replaceEntry(Entry saved) {
    if (_disposed) return;
    final index = entries.indexWhere((e) => e.id == saved.id);
    if (index == -1) return;
    entries[index] = saved;
    notifyListeners();
  }

  Future<void> updateEntry(Entry entry) async {
    _replaceEntry(await repository.updateEntry(entry));
  }

  Future<void> deleteEntry(String entryId) async {
    final path = getEntry(entryId)?.attachmentPath;
    await repository.deleteEntry(entryId);
    if (path != null) await _cleanImages([path]);
    if (_disposed) return;
    entries.removeWhere((e) => e.id == entryId);
    notifyListeners();
  }

  final Set<String> _pendingBookmarks = {};
  bool savingBookmark(String id) => _pendingBookmarks.contains(id);

  Future<void> toggleBookmark(Entry entry) async {
    if (!_pendingBookmarks.add(entry.id)) return;
    notifyListeners();
    try {
      _replaceEntry(await repository.toggleBookmark(entry));
    } finally {
      _pendingBookmarks.remove(entry.id);
      if (!_disposed) notifyListeners();
    }
  }

  void clear() {
    courses = [];
    entries = [];
    loaded = false;
  }
}

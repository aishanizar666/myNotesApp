import 'dart:typed_data';

import '../models/note_image.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/course.dart';
import '../models/entry.dart';

class NotebookRepository {
  SupabaseClient get _supabase => Supabase.instance.client;
  String get _userId {
    final user = _supabase.auth.currentUser;
    if (user == null) throw const AuthException('Please log in again.');
    return user.id;
  }

  Future<List<Course>> getCourses() async {
    final response = await _supabase
        .from('courses')
        .select()
        .eq('user_id', _userId)
        .order('created_at')
        .order('id');
    return response.map((json) => Course.fromJson(json)).toList();
  }

  Future<Course> addCourse(Course course) async {
    final response = await _supabase
        .from('courses')
        .insert({...course.toJson(), 'user_id': _userId})
        .select()
        .single();
    return Course.fromJson(response);
  }

  Future<Course> updateCourse(Course course) async {
    final response = await _supabase
        .from('courses')
        .update(course.toJson())
        .eq('id', course.id)
        .eq('user_id', _userId)
        .select()
        .single();
    return Course.fromJson(response);
  }

  Future<void> deleteCourse(String courseId) async {
    await _supabase
        .from('courses')
        .delete()
        .eq('id', courseId)
        .eq('user_id', _userId)
        .select('id')
        .single();
  }

  StorageFileApi get _images => _supabase.storage.from('note-images');

  Future<String> uploadImage(String courseId, NoteImage image) async {
    final path =
        '$_userId/$courseId/${DateTime.now().microsecondsSinceEpoch}.${image.format}';
    await _images.uploadBinary(
      path,
      image.bytes,
      fileOptions: FileOptions(contentType: 'image/${image.format}'),
    );
    return path;
  }

  Future<Uint8List> downloadImage(String path) => _images.download(path);

  Future<void> removeImages(List<String> paths) async {
    await _images.remove(paths);
  }

  Future<List<Entry>> getEntries() async {
    // RLS restricts notes to courses owned by the signed-in user.
    final response = await _supabase
        .from('notes')
        .select()
        .order('created_at', ascending: false)
        .order('id');
    return response.map((json) => Entry.fromJson(json)).toList();
  }

  Future<Entry> addEntry(Entry entry) async {
    final response = await _supabase
        .from('notes')
        .insert({...entry.toJson(), 'course_id': entry.courseId})
        .select()
        .single();
    return Entry.fromJson(response);
  }

  Future<Entry> updateEntry(Entry entry) async {
    final response = await _supabase
        .from('notes')
        .update(entry.toJson())
        .eq('id', entry.id)
        .eq('course_id', entry.courseId)
        .select()
        .single();
    return Entry.fromJson(response);
  }

  Future<Entry> toggleBookmark(Entry entry) async {
    final response = await _supabase
        .from('notes')
        .update({'is_bookmarked': !entry.isBookmarked})
        .eq('id', entry.id)
        .eq('course_id', entry.courseId)
        .select()
        .single();
    return Entry.fromJson(response);
  }

  Future<void> deleteEntry(String entryId) async {
    await _supabase
        .from('notes')
        .delete()
        .eq('id', entryId)
        .select('id')
        .single();
  }
}

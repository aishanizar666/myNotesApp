import '../data/mock_data.dart';
import '../models/course.dart';
import '../models/entry.dart';

// All data access is here. In phase 2 this class will use Supabase
// instead of the local lists.
class NotebookRepository {
  final List<Course> _courses = mockCourses();
  final List<Entry> _entries = mockEntries();

  // Fake delay so we can see the loading state.
  Future<void> _wait() => Future.delayed(const Duration(milliseconds: 500));

  Future<List<Course>> getCourses() async {
    await _wait();
    return List.from(_courses);
  }

  Future<List<Entry>> getEntries() async {
    await _wait();
    return List.from(_entries);
  }

  Future<void> addCourse(Course course) async {
    await _wait();
    _courses.add(course);
  }

  Future<void> updateCourse(Course course) async {
    await _wait();
    int index = _courses.indexWhere((c) => c.id == course.id);
    _courses[index] = course;
  }

  Future<void> deleteCourse(String courseId) async {
    await _wait();
    _courses.removeWhere((c) => c.id == courseId);
    _entries.removeWhere((e) => e.courseId == courseId);
  }

  Future<void> addEntry(Entry entry) async {
    await _wait();
    _entries.add(entry);
  }

  Future<void> updateEntry(Entry entry) async {
    await _wait();
    int index = _entries.indexWhere((e) => e.id == entry.id);
    _entries[index] = entry;
  }

  Future<void> deleteEntry(String entryId) async {
    await _wait();
    _entries.removeWhere((e) => e.id == entryId);
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/app_drawer.dart';
import '../models/course.dart';
import '../providers/notebook_provider.dart';
import 'add_course_screen.dart';
import 'course_details_screen.dart';
import '../widgets/course_card.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  late Future<void> loadFuture;

  @override
  void initState() {
    super.initState();
    loadFuture = context.read<NotebookProvider>().loadData();
  }

  Future<void> addCourse() async {
    // The form returns a Course with Navigator.pop
    final course = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (context) => const AddCourseScreen()),
    );
    if (course == null || !mounted) return;
    await context.read<NotebookProvider>().addCourse(course);
  }

  Future<void> editCourse(Course oldCourse) async {
    final course = await Navigator.push<Course>(
      context,
      MaterialPageRoute(
        builder: (context) => AddCourseScreen(course: oldCourse),
      ),
    );
    if (course == null || !mounted) return;
    await context.read<NotebookProvider>().updateCourse(course);
  }

  void deleteCourse(Course course) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete course'),
        content: Text('Delete "${course.name}" and all its entries?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<NotebookProvider>().deleteCourse(course.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Courses')),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: addCourse,
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder(
        future: loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          return Consumer<NotebookProvider>(
            builder: (context, notebook, child) {
              if (notebook.courses.isEmpty) {
                return const Center(
                  child: Text('No courses yet. Press + to add one.'),
                );
              }
              return ListView.builder(
                itemCount: notebook.courses.length,
                itemBuilder: (context, index) {
                  Course course = notebook.courses[index];
                  return CourseCard(
                    course: course,
                    entriesCount: notebook.entriesOfCourse(course.id).length,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CourseDetailsScreen(courseId: course.id),
                      ),
                    ),
                    onEdit: () => editCourse(course),
                    onDelete: () => deleteCourse(course),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

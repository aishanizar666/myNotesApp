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

  void openForm([Course? course]) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => AddCourseScreen(course: course)),
    );
  }

  bool deleting = false;

  Future<void> removeCourse(String id) async {
    setState(() => deleting = true);
    try {
      await context.read<NotebookProvider>().deleteCourse(id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not delete course. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => deleting = false);
    }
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
              removeCourse(course.id);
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
        onPressed: deleting || !context.watch<NotebookProvider>().loaded
            ? null
            : () => openForm(),
        child: const Icon(Icons.add),
      ),
      body: deleting
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder(
              future: loadFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: TextButton(
                      onPressed: () => setState(() {
                        loadFuture = context
                            .read<NotebookProvider>()
                            .loadData();
                      }),
                      child: const Text('Could not load courses. Retry'),
                    ),
                  );
                }
                return Consumer<NotebookProvider>(
                  builder: (context, notebook, child) {
                    if (notebook.courses.isEmpty) {
                      return const Center(
                        child: Text('No courses yet. Press + to add one.'),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 88),
                      itemCount: notebook.courses.length,
                      itemBuilder: (context, index) {
                        Course course = notebook.courses[index];
                        return CourseCard(
                          course: course,
                          entriesCount: notebook
                              .entriesOfCourse(course.id)
                              .length,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CourseDetailsScreen(courseId: course.id),
                            ),
                          ),
                          onEdit: () => openForm(course),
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

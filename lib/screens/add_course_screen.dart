import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/notebook_provider.dart';
import '../helpers.dart';
import '../models/course.dart';

// Used to add a new course or edit an old one.
class AddCourseScreen extends StatefulWidget {
  final Course? course;

  const AddCourseScreen({super.key, this.course});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final formKey = GlobalKey<FormState>();
  String name = '';
  String code = '';
  String instructor = '';
  String description = '';
  int color = 0xFF2196F3;

  final Map<String, int> colors = {
    'Blue': 0xFF2196F3,
    'Green': 0xFF4CAF50,
    'Orange': 0xFFFF9800,
    'Purple': 0xFF9C27B0,
    'Red': 0xFFF44336,
  };

  @override
  void initState() {
    super.initState();
    if (widget.course != null) {
      color = widget.course!.color;
    }
  }

  bool saving = false;

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();

    Course course = Course(
      id: widget.course?.id ?? '',
      name: name,
      code: code,
      instructor: instructor,
      description: description,
      color: color,
    );
    final notebook = context.read<NotebookProvider>();
    setState(() => saving = true);
    try {
      if (widget.course == null) {
        await notebook.addCourse(course);
      } else {
        await notebook.updateCourse(course);
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save course. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.course != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Course' : 'Add Course')),
      body: AbsorbPointer(
        absorbing: saving,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                TextFormField(
                  initialValue: widget.course?.name,
                  decoration: const InputDecoration(labelText: 'Course name'),
                  validator: requiredText,
                  onSaved: (value) => name = value!.trim(),
                ),
                TextFormField(
                  initialValue: widget.course?.code,
                  decoration: const InputDecoration(labelText: 'Course code'),
                  validator: requiredText,
                  onSaved: (value) => code = value!.trim(),
                ),
                TextFormField(
                  initialValue: widget.course?.instructor,
                  decoration: const InputDecoration(labelText: 'Instructor'),
                  validator: requiredText,
                  onSaved: (value) => instructor = value!.trim(),
                ),
                TextFormField(
                  initialValue: widget.course?.description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  onSaved: (value) => description = value?.trim() ?? '',
                ),
                DropdownButtonFormField<int>(
                  initialValue: colors.containsValue(color) ? color : null,
                  decoration: const InputDecoration(labelText: 'Color'),
                  items: colors.keys
                      .map(
                        (colorName) => DropdownMenuItem(
                          value: colors[colorName],
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 8,
                                backgroundColor: Color(colors[colorName]!),
                              ),
                              const SizedBox(width: 8),
                              Text(colorName),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      color = value!;
                    });
                  },
                  validator: (value) => value == null ? 'Choose a color' : null,
                ),
                ElevatedButton(
                  onPressed: saving ? null : save,
                  child: saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEdit ? 'Save' : 'Add Course'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

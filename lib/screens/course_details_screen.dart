import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../models/entry.dart';
import '../providers/notebook_provider.dart';
import 'add_entry_screen.dart';
import 'entry_details_screen.dart';
import 'ai_screen.dart';
import '../widgets/entry_tile.dart';

// The notebook of one course: its entries with search and filters.
class CourseDetailsScreen extends StatefulWidget {
  final String courseId;

  const CourseDetailsScreen({super.key, required this.courseId});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  String searchText = '';
  EntryType? selectedType; // null means all types
  bool onlyBookmarked = false;

  Future<void> addEntry(Course course) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEntryScreen(courseId: course.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotebookProvider>(
      builder: (context, notebook, child) {
        Course? course = notebook.getCourse(widget.courseId);
        if (course == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Course not found')),
          );
        }
        List<Entry> entries = notebook.searchEntries(
          course.id,
          searchText,
          selectedType,
          onlyBookmarked,
        );

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                CircleAvatar(radius: 7, backgroundColor: Color(course.color)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(course.name, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Ask about this course',
                icon: const Icon(Icons.auto_awesome),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AiScreen(courseId: course.id),
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => addEntry(course),
            child: const Icon(Icons.add),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                ),
              ),
              Row(
                children: [
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButton<EntryType?>(
                      isExpanded: true,
                      value: selectedType,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('All types'),
                        ),
                        ...EntryType.values.map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(entryTypeName(type)),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedType = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Bookmarked'),
                  Checkbox(
                    value: onlyBookmarked,
                    onChanged: (value) {
                      setState(() {
                        onlyBookmarked = value!;
                      });
                    },
                  ),
                ],
              ),
              Expanded(
                child: entries.isEmpty
                    ? const Center(child: Text('No entries'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 6, bottom: 88),
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          Entry entry = entries[index];
                          return EntryTile(
                            entry: entry,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EntryDetailsScreen(entryId: entry.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

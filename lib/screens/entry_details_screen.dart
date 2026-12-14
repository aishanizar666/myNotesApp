import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers.dart';
import '../models/course.dart';
import '../models/entry.dart';
import '../providers/notebook_provider.dart';
import 'add_entry_screen.dart';

class EntryDetailsScreen extends StatelessWidget {
  final String entryId;

  const EntryDetailsScreen({super.key, required this.entryId});

  Future<void> editEntry(BuildContext context, Entry oldEntry) async {
    final entry = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddEntryScreen(courseId: oldEntry.courseId, entry: oldEntry),
      ),
    );
    if (entry == null || !context.mounted) return;
    await context.read<NotebookProvider>().updateEntry(entry);
  }

  void deleteEntry(BuildContext context, Entry entry) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete entry'),
        content: Text('Delete "${entry.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext); // close the dialog
              Navigator.pop(context); // go back to the list
              context.read<NotebookProvider>().deleteEntry(entry.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotebookProvider>(
      builder: (context, notebook, child) {
        Entry? entry = notebook.getEntry(entryId);
        if (entry == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Entry not found')),
          );
        }
        Course? course = notebook.getCourse(entry.courseId);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Entry Details'),
            actions: [
              IconButton(
                icon: Icon(
                  entry.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                ),
                onPressed: () => notebook.toggleBookmark(entry),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => editEntry(context, entry),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => deleteEntry(context, entry),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Course: ${course?.name ?? ''}'),
                Text('Type: ${entryTypeName(entry.type)}'),
                Text('Created: ${formatDate(entry.createdAt)}'),
                if (entry.eventDate != null)
                  Text('Event date: ${formatDate(entry.eventDate!)}'),
                const Divider(height: 32),
                Text(entry.content, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        );
      },
    );
  }
}

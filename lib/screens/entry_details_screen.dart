import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/attachment_preview.dart';
import '../widgets/entry_tile.dart';
import '../helpers.dart';
import '../models/course.dart';
import '../models/entry.dart';
import '../providers/notebook_provider.dart';
import 'add_entry_screen.dart';
import 'ai_screen.dart';

class EntryDetailsScreen extends StatelessWidget {
  final String entryId;

  const EntryDetailsScreen({super.key, required this.entryId});

  Future<void> editEntry(BuildContext context, Entry oldEntry) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddEntryScreen(courseId: oldEntry.courseId, entry: oldEntry),
      ),
    );
  }

  void deleteEntry(BuildContext context, Entry entry) {
    bool deleting = false;
    Future<void> confirmDelete(
      BuildContext dialog,
      StateSetter setDialogState,
    ) async {
      setDialogState(() => deleting = true);
      try {
        await context.read<NotebookProvider>().deleteEntry(entry.id);
      } catch (_) {
        if (dialog.mounted) Navigator.pop(dialog);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not delete entry. Please try again.'),
            ),
          );
        }
        return;
      }
      if (dialog.mounted) Navigator.pop(dialog);
      if (context.mounted) Navigator.pop(context);
    }

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => PopScope(
          canPop: !deleting,
          child: AlertDialog(
            title: const Text('Delete entry'),
            content: Text('Delete "${entry.title}"?'),
            actions: [
              TextButton(
                onPressed: deleting ? null : () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: deleting
                    ? null
                    : () => confirmDelete(dialogContext, setDialogState),
                child: deleting
                    ? const CircularProgressIndicator()
                    : const Text('Delete'),
              ),
            ],
          ),
        ),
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
              BookmarkButton(entry: entry),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: notebook.savingBookmark(entry.id)
                    ? null
                    : () => editEntry(context, entry),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: notebook.savingBookmark(entry.id)
                    ? null
                    : () => deleteEntry(context, entry),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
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
                  Text('Event date: ${formatEventDate(entry.eventDate!)}'),
                const Divider(height: 32),
                Text(
                  entry.content,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final action in ['summarize', 'organize'])
                      TextButton.icon(
                        icon: const Icon(Icons.auto_awesome),
                        label: Text(
                          action == 'summarize' ? 'Summarize' : 'Organize',
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AiScreen(entry: entry, action: action),
                          ),
                        ),
                      ),
                  ],
                ),
                if (entry.attachmentPath != null) ...[
                  const SizedBox(height: 16),
                  AttachmentPreview(entry.attachmentPath!),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

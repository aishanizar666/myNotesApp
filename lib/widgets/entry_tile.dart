import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/notebook_provider.dart';
import '../models/entry.dart';

class EntryTile extends StatelessWidget {
  final Entry entry;
  final VoidCallback onTap;

  const EntryTile({super.key, required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(entry.title),
        subtitle: Text(entryTypeName(entry.type)),
        onTap: onTap,
        trailing: BookmarkButton(entry: entry),
      ),
    );
  }
}

class BookmarkButton extends StatelessWidget {
  final Entry entry;
  const BookmarkButton({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final notebook = context.watch<NotebookProvider>();
    if (notebook.savingBookmark(entry.id)) {
      return const SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(),
      );
    }
    return IconButton(
      icon: Icon(entry.isBookmarked ? Icons.bookmark : Icons.bookmark_border),
      onPressed: () async {
        try {
          await notebook.toggleBookmark(entry);
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not update bookmark. Please try again.'),
            ),
          );
        }
      },
    );
  }
}

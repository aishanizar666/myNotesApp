import 'package:flutter/material.dart';

import '../../../models/entry.dart';
import '../../../models/entry_type.dart';

class EntryTile extends StatelessWidget {
  final Entry entry;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  const EntryTile({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(entry.title),
        subtitle: Text(entryTypeName(entry.type)),
        onTap: onTap,
        trailing: IconButton(
          icon: Icon(entry.isBookmarked ? Icons.bookmark : Icons.bookmark_border),
          onPressed: onBookmark,
        ),
      ),
    );
  }
}

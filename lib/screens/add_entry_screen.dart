import 'package:image_picker/image_picker.dart';

import '../models/note_image.dart';
import '../widgets/attachment_preview.dart';

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/notebook_provider.dart';
import '../helpers.dart';
import '../models/entry.dart';

// Used to add a new entry or edit an old one.
class AddEntryScreen extends StatefulWidget {
  final String courseId;
  final Entry? entry;

  final String? draft;
  const AddEntryScreen({
    super.key,
    required this.courseId,
    this.entry,
    this.draft,
  });

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final formKey = GlobalKey<FormState>();
  String title = '';
  String content = '';
  EntryType type = EntryType.lectureNote;
  DateTime? eventDate;
  bool bookmarked = false;
  String? dateError;

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      type = widget.entry!.type;
      eventDate = widget.entry!.eventDate;
      bookmarked = widget.entry!.isBookmarked;
    }
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: eventDate ?? DateTime.now(),
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (mounted && picked != null) {
      setState(() {
        eventDate = picked;
        dateError = null;
      });
    }
  }

  NoteImage? image;
  bool removed = false;
  bool saving = false;
  String? get existingPath => removed ? null : widget.entry?.attachmentPath;

  Future<void> pickImage() async {
    setState(() => saving = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );
      if (file == null) return;
      if (await file.length() > NoteImage.maxBytes) {
        throw const FormatException('Choose an image up to 5 MB.');
      }
      final picked = NoteImage(await file.readAsBytes());
      if (mounted) setState(() => image = picked);
    } catch (e) {
      if (!mounted) return;
      final message = e is FormatException
          ? e.message
          : 'Could not open image.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> save() async {
    bool valid = formKey.currentState!.validate();

    // An important date must have an event date.
    if (type == EntryType.importantDate && eventDate == null) {
      setState(() {
        dateError = 'Please choose the event date';
      });
      valid = false;
    }
    if (!valid) return;

    formKey.currentState!.save();
    Entry entry = Entry(
      id: widget.entry?.id ?? '',
      courseId: widget.courseId,
      title: title,
      content: content,
      type: type,
      createdAt: widget.entry?.createdAt ?? DateTime.now(),
      eventDate: eventDate,
      isBookmarked: bookmarked,
      attachmentPath: existingPath,
    );
    final notebook = context.read<NotebookProvider>();
    setState(() => saving = true);
    try {
      await notebook.saveEntry(entry, image);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save entry. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void reset() {
    formKey.currentState!.reset();
    image = null;
    removed = false;
    type = widget.entry?.type ?? EntryType.lectureNote;
    setState(() {
      eventDate = widget.entry?.eventDate;
      bookmarked = widget.entry?.isBookmarked ?? false;
      dateError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.entry != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Entry' : 'Add Entry')),
      body: AbsorbPointer(
        absorbing: saving,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<EntryType>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: EntryType.values
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(entryTypeName(t)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      type = value!;
                      dateError = null;
                    });
                  },
                  validator: (value) => value == null ? 'Select a type' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: widget.entry?.title,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: requiredText,
                  onSaved: (value) => title = value!.trim(),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: widget.draft ?? widget.entry?.content,
                  decoration: const InputDecoration(labelText: 'Content'),
                  maxLines: 5,
                  validator: requiredText,
                  onSaved: (value) => content = value!.trim(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        eventDate == null
                            ? 'No event date'
                            : 'Event date: ${formatEventDate(eventDate!)}',
                      ),
                    ),
                    if (eventDate != null)
                      IconButton(
                        tooltip: 'Clear date',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => eventDate = null),
                      ),
                    TextButton(
                      onPressed: pickDate,
                      child: const Text('Choose date'),
                    ),
                  ],
                ),
                if (dateError != null)
                  Text(
                    dateError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (image != null)
                  Image.memory(
                    image!.bytes,
                    height: 180,
                    cacheWidth: 800,
                    errorBuilder: (_, _, _) => const Text('Invalid image'),
                  )
                else if (existingPath != null)
                  SizedBox(
                    height: 180,
                    child: AttachmentPreview(existingPath!),
                  ),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: pickImage,
                      icon: const Icon(Icons.image_outlined),
                      label: Text(
                        image != null || existingPath != null
                            ? 'Replace image'
                            : 'Attach image',
                      ),
                    ),
                    if (image != null || existingPath != null)
                      IconButton(
                        tooltip: 'Remove image',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() {
                          image = null;
                          removed = true;
                        }),
                      ),
                  ],
                ),
                Text(
                  'JPEG, PNG or WebP · Up to 5 MB',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                SwitchListTile(
                  title: const Text('Bookmark'),
                  value: bookmarked,
                  onChanged: (value) {
                    setState(() {
                      bookmarked = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: reset,
                      child: const Text('Reset'),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: saving ? null : save,
                        child: saving
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(isEdit ? 'Save' : 'Add Entry'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

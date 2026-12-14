import 'package:flutter/material.dart';

import '../helpers.dart';
import '../models/entry.dart';

// Used to add a new entry or edit an old one.
class AddEntryScreen extends StatefulWidget {
  final String courseId;
  final Entry? entry;

  const AddEntryScreen({super.key, required this.courseId, this.entry});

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
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        eventDate = picked;
        dateError = null;
      });
    }
  }

  void save() {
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
      id: widget.entry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      courseId: widget.courseId,
      title: title,
      content: content,
      type: type,
      createdAt: widget.entry?.createdAt ?? DateTime.now(),
      eventDate: eventDate,
      isBookmarked: bookmarked,
    );
    Navigator.pop(context, entry);
  }

  void reset() {
    formKey.currentState!.reset();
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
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
                  });
                },
                validator: (value) => value == null ? 'Select a type' : null,
              ),
              TextFormField(
                initialValue: widget.entry?.title,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: requiredText,
                onSaved: (value) => title = value!.trim(),
              ),
              TextFormField(
                initialValue: widget.entry?.content,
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
                          : 'Event date: ${formatDate(eventDate!)}',
                    ),
                  ),
                  TextButton(
                    onPressed: pickDate,
                    child: const Text('Choose date'),
                  ),
                ],
              ),
              if (dateError != null)
                Text(dateError!, style: const TextStyle(color: Colors.red)),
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
                  OutlinedButton(onPressed: reset, child: const Text('Reset')),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: save,
                    child: Text(isEdit ? 'Save' : 'Add Entry'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

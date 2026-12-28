import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/ai_service.dart';
import '../models/entry.dart';
import '../providers/notebook_provider.dart';
import 'add_entry_screen.dart';
import 'entry_details_screen.dart';

class AiScreen extends StatefulWidget {
  final String? courseId;
  final Entry? entry;
  final String action;
  const AiScreen({super.key, this.courseId, this.entry, this.action = 'ask'});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final question = TextEditingController();
  late String selectedCourseId = widget.courseId ?? '';
  bool loading = false;
  AiResult? result;
  String? error;

  @override
  void dispose() {
    question.dispose();
    super.dispose();
  }

  void reset() => setState(() {
    result = null;
    error = null;
  });

  String getButtonLabel() {
    if (widget.action == 'summarize') return 'Summarize';
    if (widget.action == 'organize') return 'Organize';
    return 'Ask';
  }

  // The server returns IDs. Look up the original notes in our provider.
  List<Entry> getSources(NotebookProvider notebook) {
    final sources = <Entry>[];
    final reply = result;
    if (reply == null) return sources;

    for (final id in reply.sources) {
      final note = notebook.getEntry(id);
      if (note == null) continue;
      if (widget.entry != null && note.id != widget.entry!.id) continue;
      if (selectedCourseId.isNotEmpty && note.courseId != selectedCourseId) {
        continue;
      }
      sources.add(note);
    }
    return sources;
  }

  void reviewDraft(Entry entry, String draft) {
    // Only the editor's Save button writes the new text to Supabase.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AddEntryScreen(
          courseId: entry.courseId,
          entry: entry,
          draft: draft,
        ),
      ),
    );
  }

  Future<void> submit() async {
    if (loading) return;
    if (widget.entry == null && question.text.trim().isEmpty) {
      setState(() => error = 'Enter a question.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      loading = true;
      result = null;
      error = null;
    });
    try {
      final reply = await context.read<AiService>().request(
        action: widget.action,
        courseId:
            widget.entry?.courseId ??
            (selectedCourseId.isEmpty ? null : selectedCourseId),
        entryId: widget.entry?.id,
        question: question.text.trim(),
      );
      if (!mounted) return;
      setState(() => result = reply);
    } catch (e) {
      if (mounted) setState(() => error = AiService.errorMessage(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notebook = context.watch<NotebookProvider>();
    final entry = widget.entry;
    final reply = result;
    final label = getButtonLabel();
    final sources = getSources(notebook);
    final hasAnswer =
        reply != null && reply.answer.isNotEmpty && sources.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(entry == null ? 'AI Assistant' : '$label note'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (entry == null) ...[
            DropdownButtonFormField<String>(
              initialValue: selectedCourseId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Course',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(value: '', child: Text('All courses')),
                for (final course in notebook.courses)
                  DropdownMenuItem(
                    value: course.id,
                    child: Text(course.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: loading
                  ? null
                  : (value) {
                      selectedCourseId = value ?? '';
                      reset();
                    },
            ),
            const SizedBox(height: 18),
            TextField(
              controller: question,
              enabled: !loading,
              maxLength: 500,
              minLines: 1,
              maxLines: 4,
              onChanged: (_) {
                if (result != null || error != null) reset();
              },
              decoration: const InputDecoration(
                labelText: 'Question',
                border: OutlineInputBorder(),
                hintText: 'What did we cover in the last lecture?',
              ),
            ),
          ] else ...[
            Text(entry.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Review the suggestion before saving. Your original note stays unchanged until you tap Save.',
            ),
          ],
          const SizedBox(height: 8),
          Text(
            entry == null
                ? 'Your question and selected note excerpts will be sent to Groq. Avoid private information.'
                : 'This note will be sent to Groq. Avoid private information.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: loading ? null : submit,
            child: Text(label),
          ),
          if (loading) const LinearProgressIndicator(),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (reply != null && !hasAnswer)
            const Text('There is not enough information in these notes.'),
          if (hasAnswer) ...[
            const Divider(height: 32),
            SelectableText(
              reply.answer,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            if (entry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => reviewDraft(entry, reply.answer),
                child: const Text('Review in editor'),
              ),
            ],
            const Divider(height: 32),
            Text('Sources', style: Theme.of(context).textTheme.titleMedium),
            for (final source in sources)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: Text(source.title),
                subtitle: Text(notebook.getCourse(source.courseId)?.name ?? ''),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  if (entry != null) {
                    Navigator.pop(context);
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EntryDetailsScreen(entryId: source.id),
                      ),
                    );
                  }
                },
              ),
          ],
        ],
      ),
    );
  }
}

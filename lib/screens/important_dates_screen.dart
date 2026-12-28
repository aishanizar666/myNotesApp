import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers.dart';
import '../widgets/app_drawer.dart';
import '../models/course.dart';
import '../models/entry.dart';
import '../providers/notebook_provider.dart';
import 'entry_details_screen.dart';

// Important dates from all courses, sorted by date.
class ImportantDatesScreen extends StatefulWidget {
  const ImportantDatesScreen({super.key});

  @override
  State<ImportantDatesScreen> createState() => _ImportantDatesScreenState();
}

class _ImportantDatesScreenState extends State<ImportantDatesScreen> {
  late Future<void> loadFuture;

  @override
  void initState() {
    super.initState();
    loadFuture = context.read<NotebookProvider>().loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Important Dates')),
      drawer: const AppDrawer(),
      body: FutureBuilder(
        future: loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => setState(() {
                  loadFuture = context.read<NotebookProvider>().loadData();
                }),
                child: const Text('Could not load dates. Retry'),
              ),
            );
          }
          return Consumer<NotebookProvider>(
            builder: (context, notebook, child) {
              List<Entry> dates = notebook.importantDates();
              if (dates.isEmpty) {
                return const Center(child: Text('No important dates'));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: dates.length,
                itemBuilder: (context, index) {
                  Entry entry = dates[index];
                  Course? course = notebook.getCourse(entry.courseId);
                  bool isPast = entry.eventDate!.isBefore(
                    DateUtils.dateOnly(DateTime.now()),
                  );
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.event,
                        color: isPast
                            ? Colors.grey
                            : Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(entry.title),
                      subtitle: Text(
                        '${course?.code ?? ''} - ${formatEventDate(entry.eventDate!)}',
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EntryDetailsScreen(entryId: entry.id),
                        ),
                      ),
                    ),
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

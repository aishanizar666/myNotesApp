import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException;
import 'package:provider/provider.dart';
import 'package:my_notes/data/ai_service.dart';
import 'package:my_notes/data/mock_data.dart';
import 'package:my_notes/providers/notebook_provider.dart';
import 'package:my_notes/screens/ai_screen.dart';

class FakeAi extends AiService {
  final AiResult reply;
  FakeAi(this.reply);
  @override
  Future<AiResult> request({
    required String action,
    String? courseId,
    String? entryId,
    String? question,
  }) async => reply;
}

void main() {
  test('AI errors distinguish deployment, transport and model failures', () {
    expect(
      AiService.errorMessage(const FunctionException(status: 404)),
      contains('404'),
    );
    expect(
      AiService.errorMessage(const FunctionException(status: 0)),
      contains('deployment'),
    );
    final error = const FunctionException(
      status: 502,
      details: {'error': 'model'},
    );
    expect(AiService.errorMessage(error), contains('Groq'));
  });
  late NotebookProvider notebook;
  setUp(() {
    notebook = NotebookProvider()
      ..courses = mockCourses()
      ..entries = mockEntries();
  });

  Widget app(AiScreen screen, AiResult reply) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: notebook),
      Provider<AiService>.value(value: FakeAi(reply)),
    ],
    child: MaterialApp(home: screen),
  );

  testWidgets('answer opens the original source', (tester) async {
    final entry = notebook.entries.first;
    await tester.pumpWidget(
      app(AiScreen(courseId: entry.courseId), AiResult('Answer', [entry.id])),
    );
    await tester.enterText(find.byType(TextField), 'What did we cover?');
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(entry.title));
    await tester.tap(find.text(entry.title));
    await tester.pumpAndSettle();
    expect(find.text('Entry Details'), findsOneWidget);
  });

  testWidgets('summary opens as unsaved draft', (tester) async {
    final entry = notebook.entries.first;
    await tester.pumpWidget(
      app(
        AiScreen(entry: entry, action: 'summarize'),
        AiResult('Short draft', [entry.id]),
      ),
    );
    await tester.tap(find.text('Summarize'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review in editor'));
    await tester.pumpAndSettle();
    expect(find.text('Short draft'), findsOneWidget);
    expect(notebook.getEntry(entry.id)!.content, entry.content);
  });

  testWidgets('no answer without usable sources', (tester) async {
    await tester.pumpWidget(
      app(const AiScreen(), const AiResult('Unsupported', ['unknown'])),
    );
    await tester.enterText(find.byType(TextField), 'Unknown?');
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not enough information'), findsOneWidget);
    expect(find.text('Unsupported'), findsNothing);
  });
}

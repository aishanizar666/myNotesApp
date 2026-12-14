import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:my_notes/helpers.dart';
import 'package:my_notes/main.dart';
import 'package:my_notes/models/entry.dart';
import 'package:my_notes/providers/notebook_provider.dart';
import 'package:my_notes/providers/user_provider.dart';

Widget buildApp() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (context) => UserProvider()),
      ChangeNotifierProvider(create: (context) => NotebookProvider()),
    ],
    child: const MyApp(),
  );
}

void main() {
  test('email and password validation', () {
    expect(validateEmail('abc'), isNotNull);
    expect(validateEmail('a@b.com'), isNull);
    expect(validatePassword('123'), isNotNull);
    expect(validatePassword('123456'), isNull);
  });

  test('search, filter and important dates', () async {
    NotebookProvider notebook = NotebookProvider();
    await notebook.loadData();

    expect(notebook.searchEntries('c1', 'setstate', null, false).length, 1);
    expect(
      notebook.searchEntries('c1', '', EntryType.lectureNote, true).length,
      1,
    );

    final dates = notebook.importantDates();
    for (int i = 1; i < dates.length; i++) {
      expect(dates[i - 1].eventDate!.isAfter(dates[i].eventDate!), false);
    }
  });

  testWidgets('empty login shows errors', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('valid login opens My Courses', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'sara@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('My Courses'), findsOneWidget);
    expect(find.text('Mobile Application Development'), findsOneWidget);
  });
}

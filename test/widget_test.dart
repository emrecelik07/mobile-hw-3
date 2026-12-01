import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:comment_list/main.dart';

void main() {
  testWidgets('sending a comment adds it to the list', (WidgetTester tester) async {
    await tester.pumpWidget(const CommentListApp());

    expect(find.text('Comment List'), findsOneWidget);
    expect(find.text('Enter a comment'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Send'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Hello!');
    await tester.tap(find.text('Send'));
    await tester.pump();

    expect(find.widgetWithText(ListTile, 'Hello!'), findsOneWidget);
    expect(find.byIcon(Icons.comment), findsOneWidget);
  });
}

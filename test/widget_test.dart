import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:comment_list/main.dart';
import 'package:comment_list/services/comment_service.dart';

void main() {
  testWidgets('sending a comment stores it in Firestore and lists it', (
    WidgetTester tester,
  ) async {
    final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
    await tester.pumpWidget(
      CommentListApp(commentService: CommentService(firestore: firestore)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Comment List'), findsOneWidget);
    expect(find.text('Enter a comment'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Send'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Hello!');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'Hello!'), findsOneWidget);
    expect(find.byIcon(Icons.comment), findsOneWidget);

    final stored = await firestore
        .collection(CommentService.collectionName)
        .get();
    expect(stored.docs.single.data()['text'], 'Hello!');
  });
}

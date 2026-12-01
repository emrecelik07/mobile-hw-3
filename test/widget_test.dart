import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:comment_list/main.dart';
import 'package:comment_list/services/comment_service.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() {
    // In-memory stand-in for the shared Cloud Firestore database.
    firestore = FakeFirebaseFirestore();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      CommentListApp(commentService: CommentService(firestore: firestore)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> addCommentAt(String text, DateTime time) {
    return firestore.collection(CommentService.collectionName).add(
      <String, dynamic>{'text': text, 'createdAt': Timestamp.fromDate(time)},
    );
  }

  testWidgets('shows the Comment List layout', (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.widgetWithText(AppBar, 'Comment List'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Enter a comment'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Send'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('sending a comment stores it in Firestore and lists it', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    await tester.enterText(find.byType(TextField), 'Hello!');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'Hello!'), findsOneWidget);
    expect(find.byIcon(Icons.comment), findsOneWidget);
    // The text field is cleared after sending.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );

    final QuerySnapshot<Map<String, dynamic>> stored = await firestore
        .collection(CommentService.collectionName)
        .get();
    expect(stored.docs.single.data()['text'], 'Hello!');
    expect(stored.docs.single.data()['createdAt'], isA<Timestamp>());
  });

  testWidgets('a comment sent by the other user appears in real time', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Hi, how are you?'), findsNothing);

    // The second user writes to the same database from their own phone.
    final CommentService otherUser = CommentService(firestore: firestore);
    await otherUser.sendComment('Hi, how are you?');
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'Hi, how are you?'), findsOneWidget);
  });

  testWidgets('oldest comment is at the top, newest at the bottom', (
    WidgetTester tester,
  ) async {
    final DateTime start = DateTime(2026, 12, 1, 9, 40);
    await addCommentAt('Hello!', start);
    await addCommentAt(
      'Hi, how are you?',
      start.add(const Duration(minutes: 1)),
    );
    await addCommentAt('See ya!', start.add(const Duration(minutes: 2)));

    await pumpApp(tester);

    final double first = tester.getCenter(find.text('Hello!')).dy;
    final double second = tester.getCenter(find.text('Hi, how are you?')).dy;
    final double third = tester.getCenter(find.text('See ya!')).dy;
    expect(first, lessThan(second));
    expect(second, lessThan(third));
  });

  testWidgets('empty comments are not sent', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNothing);
    final QuerySnapshot<Map<String, dynamic>> stored = await firestore
        .collection(CommentService.collectionName)
        .get();
    expect(stored.docs, isEmpty);
  });
}

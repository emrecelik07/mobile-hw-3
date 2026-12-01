import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/comment.dart';

/// Reads and writes comments in Cloud Firestore.
///
/// Every device running the app listens to the same `comments` collection, so
/// a message sent from one phone shows up on the other phones in real time.
class CommentService {
  CommentService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String collectionName = 'comments';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _comments =>
      _firestore.collection(collectionName);

  /// Live list of all comments, newest first.
  ///
  /// `snapshots()` emits a new list whenever any user adds a comment.
  Stream<List<Comment>> watchComments() {
    return _comments
        .orderBy(Comment.fieldCreatedAt, descending: true)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) =>
              snapshot.docs.map(Comment.fromFirestore).toList(),
        );
  }

  /// Stores a new comment. The time is set by the Firestore server so that
  /// messages from different phones are ordered correctly.
  Future<void> sendComment(String text) {
    return _comments.add(<String, dynamic>{
      Comment.fieldText: text,
      Comment.fieldCreatedAt: FieldValue.serverTimestamp(),
    });
  }
}

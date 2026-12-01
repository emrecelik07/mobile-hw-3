import 'package:cloud_firestore/cloud_firestore.dart';

/// A single message in the comment list, stored as a document in the
/// `comments` collection of Cloud Firestore.
class Comment {
  const Comment({required this.id, required this.text, this.createdAt});

  /// Builds a [Comment] from a Firestore document.
  factory Comment.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    final Object? createdAt = data[fieldCreatedAt];
    return Comment(
      id: doc.id,
      text: data[fieldText] as String? ?? '',
      // The server timestamp is null until the write reaches Firestore.
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
    );
  }

  static const String fieldText = 'text';
  static const String fieldCreatedAt = 'createdAt';

  final String id;
  final String text;
  final DateTime? createdAt;
}

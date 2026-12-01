import 'package:flutter/material.dart';

import '../models/comment.dart';
import '../services/comment_service.dart';

/// The "Comment List" screen: a text field with a Send button on top and the
/// list of comments below it. The newest comment is shown at the bottom.
///
/// Comments are stored in Cloud Firestore and the list listens to it, so
/// messages sent from another phone appear here in real time.
class CommentListScreen extends StatefulWidget {
  const CommentListScreen({super.key, required this.commentService});

  final CommentService commentService;

  @override
  State<CommentListScreen> createState() => _CommentListScreenState();
}

class _CommentListScreenState extends State<CommentListScreen> {
  final TextEditingController _controller = TextEditingController();

  late Stream<List<Comment>> _comments;

  @override
  void initState() {
    super.initState();
    _comments = widget.commentService.watchComments();
  }

  @override
  void didUpdateWidget(CommentListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.commentService != widget.commentService) {
      _comments = widget.commentService.watchComments();
    }
  }

  void _sendComment() {
    final String text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }

    _controller.clear();
    // The comment shows up in the list right away (Firestore applies local
    // writes immediately) and is synced to the other users in the background.
    widget.commentService.sendComment(text).catchError((Object error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send the comment: $error')),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Comment List')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendComment(),
                    decoration: const InputDecoration(
                      labelText: 'Enter a comment',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                ElevatedButton(
                  onPressed: _sendComment,
                  child: const Text('Send'),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Comment>>(
              stream: _comments,
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<List<Comment>> snapshot,
                  ) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Could not load comments: ${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final List<Comment> comments = snapshot.data!;
                    return ListView.builder(
                      reverse: true,
                      itemCount: comments.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Comment comment = comments[index];
                        return ListTile(
                          key: ValueKey<String>(comment.id),
                          leading: const Icon(Icons.comment),
                          title: Text(comment.text),
                        );
                      },
                    );
                  },
            ),
          ),
        ],
      ),
    );
  }
}

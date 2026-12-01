import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'screens/comment_list_screen.dart';
import 'services/comment_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Connects to the Firebase project described in
  // android/app/google-services.json.
  await Firebase.initializeApp();
  runApp(CommentListApp(commentService: CommentService()));
}

class CommentListApp extends StatelessWidget {
  const CommentListApp({super.key, required this.commentService});

  final CommentService commentService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Comment List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: CommentListScreen(commentService: commentService),
    );
  }
}

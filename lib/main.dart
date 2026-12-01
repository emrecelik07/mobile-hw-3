import 'package:flutter/material.dart';

import 'screens/comment_list_screen.dart';

void main() {
  runApp(const CommentListApp());
}

class CommentListApp extends StatelessWidget {
  const CommentListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Comment List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const CommentListScreen(),
    );
  }
}

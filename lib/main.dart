import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'screens/comment_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Connects to the Firebase project described in
  // android/app/google-services.json.
  await Firebase.initializeApp();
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

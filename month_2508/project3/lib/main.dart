import 'package:flutter/material.dart';
import 'screens/read_books_screen.dart';

void main() {
  runApp(const ReadingTrackerApp());
}

class ReadingTrackerApp extends StatelessWidget {
  const ReadingTrackerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '독서 기록 앱',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: ReadBooksScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

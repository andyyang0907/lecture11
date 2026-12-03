import 'package:flutter/material.dart';
import 'pages/book_list_page.dart';

void main() => runApp(const DataApp());

class DataApp extends StatelessWidget {
  const DataApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'data_app',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const BookListPage(),
    );
  }
}

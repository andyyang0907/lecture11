import 'package:flutter/material.dart';
import '../services/book_api.dart';

class BookDetailPage extends StatelessWidget {
  final Book book;
  const BookDetailPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  _row('编号', book.id),
                  _row('分类', book.category),
                  _row('作者', book.author),
                  _row('评分', '${book.rating} 分'),
                  _row('借阅次数', '${book.borrowCount} 次'),
                  _row('入榜月份', book.month),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '数据来源：课程统一数据集（教学演示虚构数据，非真实统计）',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(width: 80, child: Text(k, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(v)),
          ],
        ),
      );
}

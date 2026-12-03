import 'package:flutter/material.dart';
import '../services/book_api.dart';

/// 步骤一：数据链路验证页（控制台输出请求与解析结果）
class BookListPage extends StatefulWidget {
  const BookListPage({super.key});

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  String _log = '尚未请求';

  @override
  void initState() {
    super.initState();
    _verify();
  }

  Future<void> _verify() async {
    try {
      final books = await fetchBooks();
      // 控制台验证：条数与首条字段
      debugPrint('fetchBooks ok, count=${books.length}');
      debugPrint('first=${books.first.title} / ${books.first.author} '
          '/ ${books.first.rating} / ${books.first.borrowCount}');
      if (!mounted) return;
      setState(() => _log = '请求成功，共 ${books.length} 条\n'
          '首条：${books.first.title}（${books.first.author}）');
    } catch (e) {
      if (!mounted) return;
      setState(() => _log = '请求失败：${errText(e)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('data_app')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_log, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

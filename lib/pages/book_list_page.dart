import 'package:flutter/material.dart';
import '../services/book_api.dart';
import 'book_detail_page.dart';

class BookListPage extends StatefulWidget {
  const BookListPage({super.key});

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  // future 必须缓存到成员变量，否则每次 build 都会重新发请求（请求风暴）
  late Future<List<Book>> _future;

  @override
  void initState() {
    super.initState();
    _future = fetchBooks();
  }

  Future<void> _refresh() async {
    setState(() => _future = fetchBooks());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('图书借阅榜')),
      body: FutureBuilder<List<Book>>(
        future: _future,
        builder: (context, snap) {
          // 没好：加载中
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          // 坏了：错误 + 重试
          if (snap.hasError) {
            return _ErrorView(
              msg: errText(snap.error),
              onRetry: () => setState(() => _future = fetchBooks()),
            );
          }
          final books = snap.data ?? const <Book>[];
          // 空了
          if (books.isEmpty) {
            return const _EmptyView();
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: books.length,
              itemBuilder: (context, i) {
                final b = books[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(b.title),
                    subtitle: Text('${b.category} · ${b.author} · ${b.month}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('★ ${b.rating}',
                            style: const TextStyle(color: Colors.orange)),
                        Text('借阅 ${b.borrowCount}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => BookDetailPage(book: b)),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String msg;
  final VoidCallback onRetry;
  const _ErrorView({required this.msg, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text(msg),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('重试'),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text('暂无数据'),
        ],
      ),
    );
  }
}

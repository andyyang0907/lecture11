import 'package:flutter/material.dart';
import '../services/book_api.dart';
import '../services/book_cache.dart';
import 'about_page.dart';
import 'book_detail_page.dart';

class BookListPage extends StatefulWidget {
  const BookListPage({super.key});

  @override
  State<BookListPage> createState() => _BookListPageState();
}

class _BookListPageState extends State<BookListPage> {
  final _scroll = ScrollController();
  final List<Book> _books = [];

  bool _loading = true;
  bool _loadingMore = false;
  bool _fromCache = false;
  String? _error;
  int _page = 1; // 已加载到第几页
  static const _maxPage = 2;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _bootstrap();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// 冷启动：先显缓存（先旧），再请求第一页（后新）
  Future<void> _bootstrap() async {
    final cached = await BookCache.load();
    if (cached.isNotEmpty && mounted) {
      setState(() {
        _books
          ..clear()
          ..addAll(cached);
        _loading = false;
        _fromCache = true;
      });
    }
    await _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    try {
      final list = await fetchPage1();
      if (!mounted) return;
      setState(() {
        _books
          ..clear()
          ..addAll(list);
        _loading = false;
        _fromCache = false;
        _error = null;
        _page = 1;
      });
      await BookCache.save(list); // 仅成功才写缓存
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_books.isEmpty) _error = errText(e);
      });
      if (_books.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('刷新失败：${errText(e)}，已显示缓存')));
      }
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _page >= _maxPage) return;
    setState(() => _loadingMore = true);
    try {
      final list = _page == 1 ? await fetchPage2() : <Book>[];
      if (!mounted) return;
      setState(() {
        _books.addAll(list);
        _page = _page + 1;
        _loadingMore = false;
      });
      await BookCache.save(_books);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('加载更多失败：${errText(e)}')));
    }
  }

  void _onScroll() {
    if (_scroll.position.pixels >=
        _scroll.position.maxScrollExtent - 120) {
      _loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('图书借阅榜'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: '关于',
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const AboutPage())),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading && _books.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _books.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(_error!),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                setState(() => _loading = true);
                _loadFirstPage();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('重试'),
            ),
          ],
        ),
      );
    }
    if (_books.isEmpty) {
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
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: Column(
        children: [
          if (_fromCache)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              child: const Text('当前显示本地缓存，正在获取最新数据…',
                  style: TextStyle(fontSize: 12)),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              itemCount: _books.length + 1,
              itemBuilder: (context, i) {
                if (i == _books.length) return _buildFooter();
                final b = _books[i];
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
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    if (_loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_page >= _maxPage) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: Text('— 已加载全部 —', style: TextStyle(color: Colors.grey)),
        ),
      );
    }
    return const SizedBox(height: 8);
  }
}

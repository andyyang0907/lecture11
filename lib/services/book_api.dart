import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// 课程统一数据集（教学演示虚构数据，非真实统计）
const String kBase =
    'https://raw.githubusercontent.com/thiswind/flutter-book-demos/main/dataset';

class Book {
  final String id;
  final String title;
  final String category;
  final String author;
  final int rating;
  final int borrowCount;
  final String month;

  Book({
    required this.id,
    required this.title,
    required this.category,
    required this.author,
    required this.rating,
    required this.borrowCount,
    required this.month,
  });

  /// 严格版：字段缺失直接崩，用来对照兜底版
  factory Book.fromJson(Map<String, dynamic> j) => Book(
        id: j['id'] as String,
        title: j['title'] as String,
        category: j['category'] as String,
        author: j['author'] as String,
        rating: j['rating'] as int,
        borrowCount: j['borrowCount'] as int,
        month: j['month'] as String,
      );

  /// 兜底版：null 与 num 统一给默认值
  factory Book.fromJsonSafe(Map<String, dynamic> j) => Book(
        id: (j['id'] ?? '') as String,
        title: (j['title'] ?? '（无标题）') as String,
        category: (j['category'] ?? '未分类') as String,
        author: (j['author'] ?? '佚名') as String,
        rating: (j['rating'] as num?)?.toInt() ?? 0,
        borrowCount: (j['borrowCount'] as num?)?.toInt() ?? 0,
        month: (j['month'] ?? '未知') as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'author': author,
        'rating': rating,
        'borrowCount': borrowCount,
        'month': month,
      };
}

/// 三分类错误：网络层 / 超时 / 业务层
class NetException implements Exception {
  final String message;
  NetException(this.message);
  @override
  String toString() => message;
}

String errText(Object? e) {
  if (e is SocketException) return '网络不可用，请检查网络连接';
  if (e is TimeoutException) return '请求超时，请稍后再试';
  if (e is NetException) return e.message;
  return '发生未知错误';
}

Future<List<Book>> fetchBooks({String file = 'books.json'}) async {
  try {
    final resp = await http
        .get(Uri.parse('$kBase/$file'))
        .timeout(const Duration(seconds: 8));
    if (resp.statusCode != 200) {
      throw NetException('服务异常（HTTP ${resp.statusCode}）');
    }
    final list = jsonDecode(resp.body) as List;
    return [for (final j in list) Book.fromJsonSafe(j as Map<String, dynamic>)];
  } on SocketException {
    rethrow; // 网络层
  } on TimeoutException {
    rethrow; // 超时
  }
}

Future<List<Book>> fetchPage1() => fetchBooks(file: 'books_page1.json');
Future<List<Book>> fetchPage2() => fetchBooks(file: 'books_page2.json');

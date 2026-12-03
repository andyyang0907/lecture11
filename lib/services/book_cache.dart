import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'book_api.dart';

/// 最近一次成功结果的本地缓存（只有 200 成功才写，先旧后新）
class BookCache {
  static const _key = 'books_cache_v1';

  static Future<void> save(List<Book> books) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key, jsonEncode([for (final b in books) b.toJson()]));
  }

  static Future<List<Book>> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return [for (final j in list) Book.fromJsonSafe(j as Map<String, dynamic>)];
  }

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_key);
  }
}

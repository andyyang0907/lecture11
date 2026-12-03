import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:data_app/services/book_api.dart';
import 'package:data_app/services/book_cache.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('缓存写入后可读出且字段一致', () async {
    final books = [
      Book.fromJsonSafe({'id': 'b01', 'title': '跨平台之路', 'rating': 5}),
      Book.fromJsonSafe({'id': 'b02', 'title': '山河故人', 'borrowCount': 12}),
    ];
    await BookCache.save(books);

    final loaded = await BookCache.load();
    expect(loaded.length, 2);
    expect(loaded.first.title, '跨平台之路');
    expect(loaded.first.rating, 5);
    expect(loaded.last.borrowCount, 12);
  });

  test('空缓存返回空列表', () async {
    expect(await BookCache.load(), isEmpty);
  });

  test('清空缓存', () async {
    await BookCache.save([Book.fromJsonSafe({'id': 'b01', 'title': 'x'})]);
    await BookCache.clear();
    expect(await BookCache.load(), isEmpty);
  });
}

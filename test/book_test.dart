import 'package:flutter_test/flutter_test.dart';
import 'package:data_app/services/book_api.dart';

void main() {
  test('Book.fromJson 全字段解析', () {
    final b = Book.fromJson({
      'id': 'b01',
      'title': '跨平台之路',
      'category': '计算机技术',
      'author': '张承志',
      'rating': 5,
      'borrowCount': 9,
      'month': '1月',
    });
    expect(b.id, 'b01');
    expect(b.title, '跨平台之路');
    expect(b.rating, 5);
    expect(b.borrowCount, 9);
  });

  test('Book.fromJsonSafe 缺字段兜底', () {
    final b = Book.fromJsonSafe({'id': 'bx'});
    expect(b.title, '（无标题）');
    expect(b.category, '未分类');
    expect(b.author, '佚名');
    expect(b.rating, 0);
    expect(b.borrowCount, 0);
    expect(b.month, '未知');
  });

  test('toJson 往返一致', () {
    final b = Book.fromJsonSafe({'id': 'b02', 'title': '山河故人'});
    expect(b.toJson()['title'], '山河故人');
  });
}

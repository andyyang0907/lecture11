import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:data_app/pages/book_detail_page.dart';
import 'package:data_app/services/book_api.dart';

void main() {
  testWidgets('详情页展示全部字段', (tester) async {
    final b = Book.fromJsonSafe({
      'id': 'b01',
      'title': '跨平台之路',
      'category': '计算机技术',
      'author': '张承志',
      'rating': 5,
      'borrowCount': 9,
      'month': '1月',
    });

    await tester.pumpWidget(MaterialApp(home: BookDetailPage(book: b)));

    expect(find.text('跨平台之路'), findsWidgets);
    expect(find.text('计算机技术'), findsOneWidget);
    expect(find.text('张承志'), findsOneWidget);
    expect(find.text('5 分'), findsOneWidget);
    expect(find.text('9 次'), findsOneWidget);
    expect(find.text('1月'), findsOneWidget);
  });
}

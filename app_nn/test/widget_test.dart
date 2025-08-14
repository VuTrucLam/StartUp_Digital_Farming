import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_nn/main.dart'; // Điều chỉnh tên package nếu cần (xem pubspec.yaml)

void main() {
  testWidgets('Verify AgricultureApp initial screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(AgricultureApp());

    // Verify that the app bar title is displayed.
    expect(find.text('Hỗ Trợ Tư Vấn Cây'), findsOneWidget);
    expect(find.text('AI Assistant. Tuổi TB 3.2 tháng'), findsOneWidget);

    // Verify the bottom navigation bar items.
    expect(find.text('Tổng quan'), findsOneWidget);
    expect(find.text('Giống'), findsOneWidget);
    expect(find.text('Nhật ký'), findsOneWidget);
    expect(find.text('Cảnh báo'), findsOneWidget);
    expect(find.text('AI Chat'), findsOneWidget);
    expect(find.text('Số liệu'), findsOneWidget);

    // Loại bỏ các kiểm tra không liên quan đến counter.
  });
}
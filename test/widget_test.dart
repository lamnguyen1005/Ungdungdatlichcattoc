// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ung_dung_dat_lich_cat_toc/main.dart'; // Đảm bảo import đúng

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Đổi MyApp() thành HaircutApp()
    await tester.pumpWidget(const HaircutApp());

    // Các đoạn code bên dưới giữ nguyên...
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
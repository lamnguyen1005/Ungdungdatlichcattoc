import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Đã sửa thành import tương đối để hệ thống tự dò đúng file
import '../lib/screens/login_screen.dart';

void main() {
  testWidgets('Kiểm thử màn hình Đăng nhập (LoginScreen)', (WidgetTester tester) async {
    // 1. Dựng màn hình (Pump the widget)
    await tester.pumpWidget(const MaterialApp(
      home: LoginScreen(),
    ));

    // 2. Kiểm tra xem các thành phần UI có xuất hiện trên màn hình không
    expect(find.text('BARBER SHOP'), findsOneWidget);
    expect(find.text('Đăng nhập để đặt lịch'), findsOneWidget);
    expect(find.text('ĐĂNG NHẬP'), findsOneWidget);

    // 3. Kịch bản: Bấm nút Đăng nhập khi để trống tài khoản và mật khẩu
    await tester.tap(find.text('ĐĂNG NHẬP'));

    // Đợi UI cập nhật lại (hiện SnackBar)
    await tester.pump();

    // 4. Kiểm tra xem thông báo lỗi có hiện lên không
    expect(find.text('Vui lòng nhập đầy đủ tài khoản và mật khẩu!'), findsOneWidget);
  });
}
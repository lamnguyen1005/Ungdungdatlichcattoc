import 'package:flutter/material.dart';
import '../database_helper.dart';
import 'admin_screen.dart';
import 'user_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _dbHelper = DatabaseHelper();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    // 1. Kiểm thử: Validate dữ liệu đầu vào không được để trống
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập đầy đủ tài khoản và mật khẩu!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 2. Gọi Database Helper để kiểm tra đăng nhập
      final user = await _dbHelper.login(username, password);

      if (!mounted) return;

      if (user != null) {
        // 3. Phân quyền: Điều hướng theo Role
        if (user.role == 'admin') {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const AdminScreen())
          );
        } else {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => UserScreen(user: user))
          );
        }
      } else {
        // 4. Kiểm thử: Hiển thị lỗi khi sai tài khoản/mật khẩu
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Sai tài khoản hoặc mật khẩu!'),
              backgroundColor: Colors.red
          ),
        );
      }
    } catch (e) {
      // 5. Bắt lỗi ngoại lệ (Exception) trong quá trình truy vấn DB
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Đã xảy ra lỗi hệ thống: $e'),
            backgroundColor: Colors.red
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.brown, Colors.orangeAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // --- LOGO & TIÊU ĐỀ ---
                    const Icon(Icons.content_cut, size: 80, color: Colors.brown),
                    const SizedBox(height: 16),
                    const Text(
                        'BARBER SHOP',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.brown)
                    ),
                    const SizedBox(height: 8),
                    const Text(
                        'Đăng nhập để đặt lịch',
                        style: TextStyle(color: Colors.grey)
                    ),
                    const SizedBox(height: 24),

                    // --- INPUT TÀI KHOẢN ---
                    TextField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: 'Tài khoản (VD: admin hoặc user)',
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)
                        ),
                      ),
                      textInputAction: TextInputAction.next, // Hỗ trợ nút Next trên bàn phím
                    ),
                    const SizedBox(height: 16),

                    // --- INPUT MẬT KHẨU ---
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Mật khẩu',
                        prefixIcon: const Icon(Icons.lock),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)
                        ),
                      ),
                      textInputAction: TextInputAction.done, // Hỗ trợ nút Done trên bàn phím
                      onSubmitted: (_) => _login(), // Bấm Enter trên bàn phím sẽ gọi hàm Login
                    ),
                    const SizedBox(height: 24),

                    // --- NÚT ĐĂNG NHẬP ---
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.brown,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)
                          ),
                        ),
                        onPressed: _isLoading ? null : _login,
                        child: _isLoading
                            ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                            : const Text('ĐĂNG NHẬP', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // --- NÚT CHUYỂN SANG ĐĂNG KÝ ---
                    TextButton(
                      onPressed: () {
                        // Tránh chồng chất màn hình bằng Navigator.push
                        Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RegisterScreen())
                        );
                      },
                      child: const Text(
                          'Chưa có tài khoản? Đăng ký ngay',
                          style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold)
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
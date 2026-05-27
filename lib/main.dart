import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // Để hiển thị lịch tiếng Việt (nếu cần)
import 'screens/login_screen.dart';

void main() {
  runApp(const HaircutApp());
}

class HaircutApp extends StatelessWidget {
  const HaircutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barber Booking App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.brown,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
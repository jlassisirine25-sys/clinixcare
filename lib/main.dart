import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const ClinixCareApp());
}

class ClinixCareApp extends StatelessWidget {
  const ClinixCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClinixCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0D6EFD),
      ),
      home: const LoginScreen(),
    );
  }
}
import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const NextStepApp());
}

class NextStepApp extends StatelessWidget {
  const NextStepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXTSTEP',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3157C8),
      ),
      home: const LoginScreen(),
    );
  }
}

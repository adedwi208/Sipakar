import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'screens/login_screen.dart';

void main() {
  // Database SQLite diakses lewat plugin (sqflite), jadi binding harus
  // siap sebelum aplikasi jalan.
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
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

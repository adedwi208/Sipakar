import 'package:flutter/material.dart';

import 'database/database_helper.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // DEBUG SEMENTARA: cek isi database (hapus setelah selesai ngecek)
  final db = await DatabaseHelper.instance.database;
  final users = await db.rawQuery('SELECT id, nama, email FROM users');
  debugPrint('USERS: $users');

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

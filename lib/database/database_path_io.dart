import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<String> prepareDatabasePath(String dbName) async {
  final dbPath = join(await getDatabasesPath(), dbName);

  // Copy dari assets cuma kalau file belum ada di perangkat
  if (!await File(dbPath).exists()) {
    await Directory(dirname(dbPath)).create(recursive: true);
    final data = await rootBundle.load('assets/database/$dbName');
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    await File(dbPath).writeAsBytes(bytes, flush: true);
  }

  return dbPath;
}

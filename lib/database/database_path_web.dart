import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

Future<String> prepareDatabasePath(String dbName) async {
  if (!await databaseFactory.databaseExists(dbName)) {
    final data = await rootBundle.load('assets/database/$dbName');
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    await databaseFactory.writeDatabaseBytes(dbName, bytes);
  }

  return dbName;
}

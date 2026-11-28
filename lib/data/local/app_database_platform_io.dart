import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void initializePlatformDatabase() {
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

Future<Database> openPlatformDatabase({
  required int version,
  required OnDatabaseConfigureFn onConfigure,
  required OnDatabaseCreateFn onCreate,
  required OnDatabaseVersionChangeFn onUpgrade,
}) async {
  initializePlatformDatabase();

  String dbPath;
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    final docDir = await getApplicationDocumentsDirectory();
    dbPath = p.join(docDir.path, 'english_academy_app', 'english_academy.db');
    final directory = Directory(p.dirname(dbPath));
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
  } else {
    final defaultDatabasesPath = await getDatabasesPath();
    dbPath = p.join(defaultDatabasesPath, 'english_academy.db');
  }

  return openDatabase(
    dbPath,
    version: version,
    onConfigure: onConfigure,
    onCreate: onCreate,
    onUpgrade: onUpgrade,
  );
}

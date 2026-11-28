import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

void initializePlatformDatabase() {
  databaseFactory = databaseFactoryFfiWeb;
}

Future<Database> openPlatformDatabase({
  required int version,
  required OnDatabaseConfigureFn onConfigure,
  required OnDatabaseCreateFn onCreate,
  required OnDatabaseVersionChangeFn onUpgrade,
}) async {
  initializePlatformDatabase();
  return databaseFactoryFfiWeb.openDatabase(
    'english_academy.db',
    options: OpenDatabaseOptions(
      version: version,
      onConfigure: onConfigure,
      onCreate: onCreate,
      onUpgrade: onUpgrade,
    ),
  );
}

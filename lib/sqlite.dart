import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Sqliteme {
  static Database? _db;

  Future<Database?> get db3 async {
    if (_db == null) {
      _db = await intial();
    } else {
      return _db;
    }
    return _db;
  }

  intial() async {
    var databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'food.db');

    Database mydatabase = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return mydatabase;
  }

  _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE fevo (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          url TEXT
          )
          ''');
    print('Database Created Version $version');
  }

  _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('On Upgrade database from $oldVersion to $newVersion');
  }

  readData(String sql) async {
    Database? mydatabase = await db3;
    List<Map> list = await mydatabase!.rawQuery(sql);
    return list;
  }

  insertData(String sql) async {
    Database? mydatabase = await db3;
    int list = await mydatabase!.rawInsert(sql);
    return list;
  }

  updateData(String sql) async {
    Database? mydatabase = await db3;
    int list = await mydatabase!.rawUpdate(sql);
    return list;
  }

  deleteData(String sql) async {
    Database? mydatabase = await db3;
    int list = await mydatabase!.rawDelete(sql);
    return list;
  }
}

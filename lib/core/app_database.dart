import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    try {
      return await openDatabase(
        join(await getDatabasesPath(), 'commerce.db'),
        version: 1,
        onCreate: (db, version) => db.execute(
          'CREATE TABLE favorites (owner TEXT NOT NULL, id TEXT NOT NULL, '
          'payload TEXT NOT NULL, PRIMARY KEY (owner, id))',
        ),
      );
    } catch (_) {
      _database = null;
      rethrow;
    }
  }
}

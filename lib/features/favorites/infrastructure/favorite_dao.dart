import '../../../core/app_database.dart';

class FavoriteDao {
  const FavoriteDao(this.owner, this.appDatabase);
  final String owner;
  final AppDatabase appDatabase;

  Future<List<String>> getFavorites() async {
    final db = await appDatabase.database;
    final rows = await db.query(
      'favorites',
      where: 'owner = ?',
      whereArgs: [owner],
      orderBy: 'rowid DESC',
    );
    return rows.map((row) => row['payload'] as String).toList();
  }

  Future<void> toggleFavorite(String id, String payload) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'favorites',
        columns: ['id'],
        where: 'owner = ? AND id = ?',
        whereArgs: [owner, id],
        limit: 1,
      );
      if (rows.isEmpty) {
        await txn.insert('favorites', {
          'owner': owner,
          'id': id,
          'payload': payload,
        });
      } else {
        await txn.delete(
          'favorites',
          where: 'owner = ? AND id = ?',
          whereArgs: [owner, id],
        );
      }
    });
  }

  Future<void> removeFavorite(String id) async {
    final db = await appDatabase.database;
    await db.delete(
      'favorites',
      where: 'owner = ? AND id = ?',
      whereArgs: [owner, id],
    );
  }
}

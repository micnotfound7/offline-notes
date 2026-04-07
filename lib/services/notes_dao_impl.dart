import '../models/note.dart';
import 'database_helper.dart';

Future<int> insert(Note note) async {
  final db = await DatabaseHelper.database;
  return db.insert('notes', note.toMap());
}

Future<List<Note>> getAll() async {
  final db = await DatabaseHelper.database;
  final maps = await db.query('notes', orderBy: 'created_at DESC');
  return maps.map((m) => Note.fromMap(m)).toList();
}

Future<List<Note>> search(String query) async {
  final db = await DatabaseHelper.database;
  final maps = await db.query(
    'notes',
    where: 'title LIKE ? OR content LIKE ?',
    whereArgs: ['%$query%', '%$query%'],
  );
  return maps.map((m) => Note.fromMap(m)).toList();
}

Future<int> update(Note note) async {
  final db = await DatabaseHelper.database;
  return db.update(
    'notes',
    note.toMap(),
    where: 'id = ?',
    whereArgs: [note.id],
  );
}

Future<int> delete(int id) async {
  final db = await DatabaseHelper.database;
  return db.delete('notes', where: 'id = ?', whereArgs: [id]);
}

Future<int> toggleFavorite(int id, bool fav) async {
  final db = await DatabaseHelper.database;
  return db.update(
    'notes',
    {'is_favorite': fav ? 1 : 0},
    where: 'id = ?',
    whereArgs: [id],
  );
}

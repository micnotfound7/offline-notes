import '../models/note.dart';
import 'notes_dao_impl.dart'
    if (dart.library.html) 'notes_dao_web.dart'
    as impl;

class NotesDao {
  static Future<int> insert(Note note) => impl.insert(note);

  static Future<List<Note>> getAll() => impl.getAll();

  static Future<List<Note>> search(String query) => impl.search(query);

  static Future<int> update(Note note) => impl.update(note);

  static Future<int> delete(int id) => impl.delete(id);

  static Future<int> toggleFavorite(int id, bool fav) =>
      impl.toggleFavorite(id, fav);
}

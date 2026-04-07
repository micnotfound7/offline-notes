import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

const _notesKey = 'offline_notes_data';
const _nextIdKey = 'offline_notes_next_id';

Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

Future<List<Note>> _loadNotesFromPrefs() async {
  final prefs = await _prefs();
  final jsonString = prefs.getString(_notesKey);
  if (jsonString == null || jsonString.isEmpty) {
    return [];
  }
  final list = jsonDecode(jsonString) as List<dynamic>;
  return list
      .map((item) => Note.fromMap(Map<String, dynamic>.from(item as Map)))
      .toList();
}

Future<void> _saveNotes(List<Note> notes) async {
  final prefs = await _prefs();
  final jsonString = jsonEncode(notes.map((note) => note.toMap()).toList());
  await prefs.setString(_notesKey, jsonString);
}

Future<int> insert(Note note) async {
  final prefs = await _prefs();
  final notes = await _loadNotesFromPrefs();
  final nextId = prefs.getInt(_nextIdKey) ?? 1;
  final noteWithId = Note(
    id: nextId,
    title: note.title,
    content: note.content,
    isFavorite: note.isFavorite,
    createdAt: note.createdAt,
    category: note.category,
  );
  notes.insert(0, noteWithId);
  await _saveNotes(notes);
  await prefs.setInt(_nextIdKey, nextId + 1);
  return nextId;
}

Future<List<Note>> getAll() async {
  final notes = await _loadNotesFromPrefs();
  notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return notes;
}

Future<List<Note>> search(String query) async {
  final notes = await _loadNotesFromPrefs();
  final lower = query.toLowerCase();
  return notes.where((note) {
    return note.title.toLowerCase().contains(lower) ||
        note.content.toLowerCase().contains(lower);
  }).toList();
}

Future<int> update(Note note) async {
  final notes = await _loadNotesFromPrefs();
  final index = notes.indexWhere((item) => item.id == note.id);
  if (index == -1) return 0;
  notes[index] = note;
  await _saveNotes(notes);
  return 1;
}

Future<int> delete(int id) async {
  final notes = await _loadNotesFromPrefs();
  notes.removeWhere((note) => note.id == id);
  await _saveNotes(notes);
  return 1;
}

Future<int> toggleFavorite(int id, bool fav) async {
  final notes = await _loadNotesFromPrefs();
  final index = notes.indexWhere((note) => note.id == id);
  if (index == -1) return 0;
  notes[index] = Note(
    id: notes[index].id,
    title: notes[index].title,
    content: notes[index].content,
    isFavorite: fav,
    createdAt: notes[index].createdAt,
    category: notes[index].category,
  );
  await _saveNotes(notes);
  return 1;
}

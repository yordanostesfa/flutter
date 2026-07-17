import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../services/database_helper.dart';

/// Lightweight state holder for the notes list.
///
/// Using ChangeNotifier (no extra package) keeps the project lean and works
/// perfectly fine for this scale.
class NotesProvider extends ChangeNotifier {
  NotesProvider({DatabaseHelper? db})
      : _db = db ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  List<Note> _notes = [];
  String _query = '';
  bool _loading = false;
  String? _error;

  List<Note> get notes => List.unmodifiable(_notes);
  String get query => _query;
  bool get loading => _loading;
  String? get error => _error;
  bool get isEmpty => _notes.isEmpty;

  Future<void> loadNotes({String query = ''}) async {
    _loading = true;
    _error = null;
    _query = query;
    notifyListeners();
    try {
      _notes = await _db.getAllNotes(query: query);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Note> saveNote({
    int? id,
    required String title,
    required String content,
  }) async {
    final now = DateTime.now();
    if (id == null) {
      final note = Note(
        title: title,
        content: content,
        createdAt: now,
        updatedAt: now,
      );
      final newId = await _db.insertNote(note);
      final saved = note.copyWith(id: newId);
      _notes = [saved, ..._notes];
      notifyListeners();
      return saved;
    } else {
      final existing = await _db.getNoteById(id);
      if (existing == null) {
        throw StateError('Note $id not found');
      }
      final updated = existing.copyWith(
        title: title,
        content: content,
        updatedAt: now,
      );
      await _db.updateNote(updated);
      _notes = _notes.map((n) => n.id == id ? updated : n).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      notifyListeners();
      return updated;
    }
  }

  Future<void> deleteNote(int id) async {
    await _db.deleteNote(id);
    _notes = _notes.where((n) => n.id != id).toList();
    notifyListeners();
  }
}

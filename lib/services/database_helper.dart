import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/note.dart';

/// SQLite-backed persistence for Notes.
///
/// Why a singleton-ish helper: sqflite's `openDatabase` is async and the
/// first call has to set up the schema. Centralising the open/init logic
/// avoids racing the DB creation across multiple screens.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'notes.db';
  static const _dbVersion = 1;
  static const _table = 'notes';

  Database? _db;

  Future<Database> get database async {
    return _db ??= await _init();
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            createdAt INTEGER NOT NULL,
            updatedAt INTEGER NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_notes_updatedAt ON $_table(updatedAt DESC)',
        );
      },
    );
  }

  Future<int> insertNote(Note note) async {
    final db = await database;
    final map = note.toMap()..remove('id');
    return db.insert(_table, map);
  }

  Future<int> updateNote(Note note) async {
    final db = await database;
    return db.update(
      _table,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Note>> getAllNotes({String query = ''}) async {
    final db = await database;
    if (query.trim().isEmpty) {
      final rows = await db.query(_table, orderBy: 'updatedAt DESC');
      return rows.map(Note.fromMap).toList();
    }
    final like = '%${query.trim()}%';
    final rows = await db.query(
      _table,
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: [like, like],
      orderBy: 'updatedAt DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<Note?> getNoteById(int id) async {
    final db = await database;
    final rows = await db.query(_table, where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Note.fromMap(rows.first);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}

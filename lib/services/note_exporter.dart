import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/note.dart';

/// Builds a human-readable .txt file for a note (or all notes) and
/// returns the file path. Also offers a quick share trigger.
class NoteExporter {
  /// Exports a single note to a .txt file in the app's documents dir.
  /// Returns the file path.
  static Future<File> exportNoteToFile(Note note) async {
    final dir = await getApplicationDocumentsDirectory();
    final safeTitle = _sanitiseFilename(
      note.title.isEmpty ? 'note' : note.title,
    );
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(note.updatedAt);
    final path = p.join(dir.path, '${safeTitle}_$stamp.txt');
    final file = File(path);
    await file.writeAsString(_formatNote(note), flush: true);
    return file;
  }

  /// Exports all notes into a single "all_notes_<timestamp>.txt".
  static Future<File> exportAllNotesToFile(List<Note> notes) async {
    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final path = p.join(dir.path, 'all_notes_$stamp.txt');
    final file = File(path);
    final buffer = StringBuffer()
      ..writeln('OFFLINE NOTES — EXPORT')
      ..writeln('Generated: ${DateTime.now()}')
      ..writeln('Total notes: ${notes.length}')
      ..writeln('=' * 60)
      ..writeln();
    for (final n in notes) {
      buffer.writeln(_formatNote(n));
      buffer.writeln('-' * 60);
      buffer.writeln();
    }
    await file.writeAsString(buffer.toString(), flush: true);
    return file;
  }

  /// Share the file (mobile/desktop). Falls back silently if the platform
  /// can't share — the file is still written and the path returned.
  static Future<void> shareFile(File file, {String? text}) async {
    try {
      await Share.shareXFiles(
        [XFile(file.path)],
        text: text ?? 'Note export',
      );
    } catch (_) {
      // ignore — sharing is best-effort
    }
  }

  static String _formatNote(Note note) {
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    return [
      note.title.isEmpty ? '(untitled)' : note.title,
      'Created: ${fmt.format(note.createdAt)}',
      'Updated: ${fmt.format(note.updatedAt)}',
      '',
      note.content,
    ].join('\n');
  }

  static String _sanitiseFilename(String name) {
    final cleaned = name
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .trim();
    final limited = cleaned.length > 40
        ? cleaned.substring(0, 40)
        : cleaned;
    return limited.isEmpty ? 'note' : limited;
  }
}

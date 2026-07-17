# Notepad

A clean, offline notepad built with Flutter + SQLite. Light/dark mode,
full-text search, and per-note `.txt` export.

## Features

- Create / edit / delete notes (SQLite, fully offline)
- Live search over title + content
- Light & dark theme toggle
- Export a single note or all notes to `.txt` (Share supported)
- Single-instance database helper (no init races)

## Project layout

```
lib/
  main.dart                 # App entry; installs sqflite_ffi on desktop
  models/note.dart
  providers/
    notes_provider.dart
    theme_provider.dart
  screens/
    home_screen.dart
    note_editor_screen.dart
  services/
    database_helper.dart    # SQLite wrapper
    note_exporter.dart      # .txt export + share
test/
  note_test.dart
```

## Run on Windows / macOS / Linux (desktop `.exe` / `.app`)

The most common reason the app shows
`Error: Bad state: databaseFactory not initialized` on a Windows build is
that `sqflite` was used without installing the FFI factory.

This project already wires that up in `lib/main.dart` and adds
`sqflite_common_ffi` as a dependency, so you only need to:

```bash
cd notepad_app
flutter pub get
flutter run -d windows        # uses the .exe under build\windows\x64\runner\Release\
```

To produce a release `.exe`:

```bash
flutter build windows --release
# Output: build\windows\x64\runner\Release\notepad_app.exe
```

To produce an installer, use the standard Flutter packaging — or just
zip `build\windows\x64\runner\Release\` and ship the `.exe` inside.

## Run on Android / iOS / Web

```bash
flutter run
```

The FFI init is skipped on mobile and web (where the platform's
`sqflite` implementation is used directly).

## Testing

```bash
flutter test
```

`note_test.dart` is platform-agnostic (it only tests the `Note` model).

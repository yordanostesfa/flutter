# Building the Windows `.exe`

From the `notepad_app/` project root:

```powershell
flutter pub get
flutter build windows --release
```

The release executable is at:

```
build\windows\x64\runner\Release\notepad_app.exe
```

To distribute, zip the entire `Release\` folder (it includes the runtime
DLLs that `notepad_app.exe` needs).

## Why a previous build failed with
"Error: Bad state: databaseFactory not initialized"

`sqflite` only ships a Dart VM implementation on Android/iOS. On
Windows it relies on `sqflite_common_ffi`, which must be installed
before any call to `openDatabase`. `lib/main.dart` does this at app
startup, and `pubspec.yaml` declares the dependency. As long as both
are present, the error is gone.

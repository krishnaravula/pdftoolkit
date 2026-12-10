# Contributing

Thanks for helping improve PDF Tools.

## Before opening a pull request

Read `README.md` and `AGENTS.md`, then run:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
```

For Android, native, plugin, manifest, storage, or PDFium changes, also run:

```bash
flutter build apk --debug
```

## Project boundaries

- PDF processing stays on-device.
- Do not add accounts, uploads, analytics, tracking, ads, billing, or a backend.
- Preserve Android default-PDF-viewer intent handling and scoped-storage behavior.
- Never commit keystores, `android/key.properties`, passwords, document contents, or private paths.

Use the issue templates for bugs and feature requests. For security issues, follow `SECURITY.md`.
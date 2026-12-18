# WinStrap

Lightweight Windows workstation setup wizard built with Flutter and Dart. Automates post-install developer machine provisioning via silent `winget` installs and direct installer downloads.

## Features

- **Curated App Bundles**: Select developer tools, browsers, runtimes, and utilities from a structured checklist.
- **Silent Provisioning**: Installs selected packages unattended using Windows Package Manager (`winget`) with direct download fallbacks.
- **Native Windows Desktop App**: Fast Flutter desktop UI with real-time installation progress tracking.

## Requirements

- Windows 10/11 with `winget` (App Installer)
- Flutter `3.x` and Dart `3.x` for building from source

## Build & Test

```bash
git clone https://github.com/T58574/winstrap.git
cd winstrap

flutter pub get
flutter test
flutter run -d windows
```

## License

MIT. See [LICENSE](LICENSE).

# Frontend (Flutter)

This directory will contain the Flutter application code.  

> **Note:** if you can't run Flutter in this environment, use the web
> version at the repository root (`server.js`) which implements equivalent
> functionality in Node/Express.

### Setup

1. Install Flutter SDK according to the official docs: https://flutter.dev/docs/get-started/install
2. Run `flutter create .` in this directory to initialize the project (overwrite `lib/` with the scaffolding provided here).
3. Add Firebase packages to `pubspec.yaml` (additional packages are already included):
   ```yaml
   dependencies:
     flutter:
       sdk: flutter
     firebase_core: ^2.0.0
     firebase_auth: ^4.0.0
     cloud_firestore: ^4.0.0
     firebase_storage: ^11.0.0
     cloud_functions: ^4.0.0
     provider: ^6.0.0
     pdf: ^3.8.1
     printing: ^5.9.0
     image_picker: ^0.8.7+4
   ```
4. Place your platform config files (`google-services.json`, `GoogleService-Info.plist`) into the appropriate folders.
5. Run `flutter pub get` to install dependencies.

### Structure

- `lib/main.dart` – entry point, theme setup, and authentication gate
- `lib/screens/` – UI screens (login, timeline, incident detail, upload, settings)
- `lib/models/` – data models such as `Incident`, `UserProfile`
- `lib/services/` – Firebase interaction code (auth, firestore, storage, cloud functions); includes helpers for AI analysis, law suggestions and report generation
- `lib/widgets/` – shared UI components (e.g., theme switcher)

> The sample `main.dart` below demonstrates theming and initialization.

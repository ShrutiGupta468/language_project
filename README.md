# language_project

A new Flutter project.

## Local Setup & Configuration

This project contains configuration, dependency, and API secret files that are ignored by Git to protect sensitive keys. To run this project locally, you must recreate these files using the provided `.example` templates.

### Setup Instructions

1. **Recreate `pubspec.yaml`**:
   Copy the `pubspec.yaml.example` file and rename it to `pubspec.yaml` at the root of the project:
   ```bash
   cp pubspec.yaml.example pubspec.yaml
   ```

2. **Recreate `lib/main.dart`**:
   Copy the `lib/main.dart.example` file and rename it to `lib/main.dart` under the `lib` folder. Open the file and fill in your Supabase project credentials:
   ```bash
   cp lib/main.dart.example lib/main.dart
   ```

3. **Recreate API Constant files**:
   * Copy the Zego/Agora configuration template:
     ```bash
     cp lib/screens/contants.dart.example lib/screens/contants.dart
     ```
     Open `lib/screens/contants.dart` and insert your Zego/Agora App ID and App Sign.
   * Copy the Google Translate service template:
     ```bash
     cp lib/services/translator_service.dart.example lib/services/translator_service.dart
     ```
     Open `lib/services/translator_service.dart` and add your Google Translate API key if needed.
   * Copy the Firebase Cloud Messaging notification service template:
     ```bash
     cp lib/services/notification_service.dart.example lib/services/notification_service.dart
     ```
     Open `lib/services/notification_service.dart` and add your Firebase Cloud Messaging Server Key if needed.

4. **Recreate `.env` file (Optional)**:
   Copy `.env.example` to `.env` if you use environment-based configurations:
   ```bash
   cp .env.example .env
   ```

5. **Fetch dependencies and run**:
   Once all the files are in place, run:
   ```bash
   flutter pub get
   flutter run
   ```

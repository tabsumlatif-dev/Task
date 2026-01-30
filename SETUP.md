# Setup Instructions

## Prerequisites
- Flutter SDK 3.6.1 or higher
- Dart SDK

## Step-by-Step Setup

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Generate Code
This project uses code generation for:
- JSON serialization (models)
- Drift database (SQLite)

Run the following command to generate all required files:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**Note**: If you encounter errors, try:
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. Run the App
```bash
flutter run
```

### 4. Run Tests
```bash
flutter test
```

## Generated Files
The following files will be generated (do not edit manually):
- `lib/data/models/*.g.dart` - JSON serialization
- `lib/data/database/app_database.g.dart` - Drift database

## Troubleshooting

### Code Generation Errors
- Ensure all dependencies are installed: `flutter pub get`
- Clean build: `flutter clean`
- Delete generated files and regenerate: `flutter pub run build_runner clean`

### Database Errors
- If you see database-related errors, ensure code generation completed successfully
- Check that `app_database.g.dart` exists in `lib/data/database/`

### Import Errors
- Run `flutter pub get` again
- Ensure all generated files are present
- Restart your IDE/editor

## Testing Credentials
Use any valid credentials from DummyJSON:
- Username: `kminchelle`
- Password: `0lelplR`

Or any other test user from the DummyJSON API.

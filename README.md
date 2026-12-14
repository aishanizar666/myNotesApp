# My Courses Notebook - Phase 1

A Flutter app to keep notes for each university course.
Phase 1 uses local sample data (no database and no real login yet).

## How to run
```
flutter pub get
flutter run
```
To log in, enter any valid email and a password with at least 6 characters.

## Folders
- `lib/models` - Course and Entry classes
- `lib/data` - sample data and the repository (will use Supabase in phase 2)
- `lib/providers` - state management with provider
- `lib/screens` - all the screens
- `lib/widgets` - drawer, course card, entry tile
- `lib/helpers.dart` - validators and date format

## Tests
```
flutter test
```

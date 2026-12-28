# My Courses Notebook - Phase 3

A Flutter app to keep notes for each university course.
Flutter uses Provider, Supabase Auth, PostgreSQL and private Storage. The optional assistant uses a Supabase Edge Function and Groq.

## How to run
```
flutter pub get
flutter run
```
Use the configured Phase 2 Supabase project with courses, notes, owner RLS and the private note-images bucket. Register or sign in with a real test account. Confirm the email if prompted. See [Phase 3 setup and test cases](PHASE3.md) to enable AI. No AI key is needed for ordinary notebook use.

## Folders
- `lib/models` - Course and Entry classes
- `lib/data` - Supabase repository, AI service and local test fixtures
- `lib/providers` - state management with provider
- `lib/screens` - all the screens
- `lib/widgets` - drawer, course card, entry tile
- `lib/helpers.dart` - validators and date format

## Database setup

See the [relationship diagram](supabase/relationships.md). For a **new** Supabase project, use SQL Editor to run the following files in order. Skip the first two steps on the original project where the tables and policies already exist.

1. [Tables and foreign keys](supabase/schema.sql) creates the tables with RLS enabled.
2. [Access policies](supabase/rls_policies.sql) grants signed-in users CRUD access to their own data.
3. [Private image storage](supabase/note_images.sql) creates the note-images bucket and its three access policies. Skip this step if already configured.
4. For a different project, update the Supabase URL and publishable key in lib/main.dart. Follow [AI setup](PHASE3.md) and match the deployed URL slug in lib/data/ai_service.dart.

After adding an image to a note in each of two test accounts, follow [the read-only isolation check](supabase/check_isolation.sql). The viewer should see only their own course, note and image metadata.

## Tests

For web session testing, run `flutter run -d web-server` and open
`http://localhost:7357` in a regular browser profile. Sign in, reload,
then close and reopen the same URL in the same profile without logging out.
My Courses should appear. After Logout, reload and verify that Login appears.
Changing the port or browser profile changes which saved session is available.

Manual checks reported by the project team on the running app

| Action | Expected | Observed |
|---|---|---|
| Switch between two accounts | Each account sees its own data | Accounts showed separate data in the app |
| Add, edit and delete notes | Changes appear in the notebook | All three operations worked |
| Delete a course containing notes | Its notes are removed | Related notes were deleted |
| Attach a photo | Image saves in Storage | Image saved. The bucket has three authenticated policies |

These UI checks do not establish direct access restrictions on stored images.

```
flutter test
```

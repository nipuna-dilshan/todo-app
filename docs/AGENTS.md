# Agent Instructions

## Read First
`prd.md`, `design.md`, `task.md`.

## Stack
Flutter, Dart (null safety), firebase_core, firebase_auth, cloud_firestore, google_fonts.
Firebase is already initialized. Do not recreate the config.

## Structure
```
lib/
  main.dart
  theme/app_theme.dart
  models/task.dart
  services/auth_service.dart
  services/task_service.dart
  screens/ splash, login, signup, forgot_password, home (bottom navigation), task_list, completed, task_form, profile
  widgets/ task_tile, confirm_dialog, primary_button, app_text_field
```
Screen and widget files are snake_case `.dart` files (for example `login_screen.dart`).

## Rules
- Only the services talk to Firebase.
- State: StreamBuilder and setState only. No Provider.
- Tasks, Completed and Profile use one task stream, filtered in Dart.
- Create streams once in initState, not in build.
- Colors and text styles come from the theme.
- Validate email, password (6+ characters) and matching confirm password.
- Show friendly messages for FirebaseAuthException, never raw errors.
- Do not leave a spinner waiting on a Firestore write when offline.
- After log out or log in, clear the navigation stack.
- Check `mounted` after an await. Dispose controllers. Handle a null createdAt.
- Do not add features outside `prd.md`. Ask before adding a package.

## Workflow
Do one section of `task.md`, run `flutter analyze`, tick it, then stop.

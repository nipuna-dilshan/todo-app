# Tasks

## 1. Setup
- [x] Create project and initialize Firebase
- [x] Add firebase_auth, cloud_firestore, google_fonts
- [ ] Console: enable Email/Password, create Firestore database
- [ ] Console: publish rules:
      match /users/{uid}/tasks/{taskId} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
- [x] app_theme.dart and shared widgets

## 2. Auth
- [x] AuthService
- [x] Splash, Login, Sign Up, Forgot Password
- [x] Temporary home screen with a log out button

## 3. Tasks data and UI (core of the assignment)
- [x] Task model and TaskService (stream, add, update, toggle, delete)
- [x] Home screen with bottom navigation (replaces the temporary home)
- [x] Task list: loading, empty, error, data
- [x] Completed tab with its own empty state
- [x] New and Edit Task form
- [x] Delete dialog and SnackBars

## 4. Profile
- [x] Profile screen with counts, log out dialog

## 5. Test and Submit
- [ ] CRUD, tick, live update from the Console
- [ ] Two users see only their own tasks
- [ ] flutter analyze clean
- [ ] README with Firebase setup steps
- [ ] flutter clean, ZIP, open the ZIP to check

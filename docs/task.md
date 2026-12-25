# Tasks

## 1. Setup
- [x] Create project and initialize Firebase
- [ ] Add firebase_auth, cloud_firestore, google_fonts
- [ ] Console: enable Email/Password, create Firestore database
- [ ] Console: publish rules:
      match /users/{uid}/tasks/{taskId} {
        allow read, write: if request.auth != null && request.auth.uid == uid;
      }
- [ ] app_theme.dart and shared widgets

## 2. Auth
- [ ] AuthService
- [ ] Splash, Login, Sign Up, Forgot Password
- [ ] Temporary home screen with a log out button

## 3. Tasks data and UI (core of the assignment)
- [ ] Task model and TaskService (stream, add, update, toggle, delete)
- [ ] Home screen with bottom navigation (replaces the temporary home)
- [ ] Task list: loading, empty, error, data
- [ ] Completed tab with its own empty state
- [ ] New and Edit Task form
- [ ] Delete dialog and SnackBars

## 4. Profile
- [ ] Profile screen with counts, log out dialog

## 5. Test and Submit
- [ ] CRUD, tick, live update from the Console
- [ ] Two users see only their own tasks
- [ ] flutter analyze clean
- [ ] README with Firebase setup steps
- [ ] flutter clean, ZIP, open the ZIP to check

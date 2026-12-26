# My Tasks

A Flutter to-do app with Firebase Authentication and Cloud Firestore. Tasks are
stored per user at `users/{uid}/tasks/{taskId}` and update in real time. Tasks
support title, description, completion status, optional due date and category,
priority, and creation timestamp. The Tasks tab filters its live active-task
list by title, description, category, or priority.

## Firebase setup

The checked-in FlutterFire configuration and native Firebase files target the
Android and iOS apps already configured for this project. In Firebase Console:

1. Open the Firebase project used by `lib/firebase_options.dart`.
2. In **Authentication → Sign-in method**, enable **Email/Password**.
3. Create a **Cloud Firestore** database.
4. In **Firestore → Rules**, publish these rules:

   ```text
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{uid}/tasks/{taskId} {
         allow read, write: if request.auth != null && request.auth.uid == uid;
       }
     }
   }
   ```

The app configuration files are `lib/firebase_options.dart`,
`android/app/google-services.json`, and `ios/Runner/GoogleService-Info.plist`.
If you connect a different Firebase project, configure its Android and iOS apps
with the FlutterFire CLI and replace the corresponding generated configuration
files.

## Run and verify

```sh
flutter pub get
flutter run
```

Run the automated checks with:

```sh
flutter analyze
flutter test
```

## Manual Firebase checks

After Firebase Authentication and Firestore are configured:

1. Create an account, add a task, edit it, mark it complete, undo completion,
   and delete it. Confirm each action updates the app.
2. Add or change a task document in Firestore and confirm the app updates
   without restarting.
3. Create a second account and confirm it cannot see the first account's tasks.

The profile shows the signed-in user's name and email alongside total, active,
and completed task counts.

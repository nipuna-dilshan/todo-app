# My Tasks: Product Requirements

## Overview
A Flutter to-do app using Firebase Auth and Cloud Firestore with real-time updates.
Assignment: Flutter Firebase CRUD and Real-time Updates.

## Requirements
| ID | Requirement |
|----|-------------|
| FR-01 | Create a task. Title required (trimmed), description optional |
| FR-02 | Tasks tab shows own active tasks, Completed tab shows completed ones, newest first, with ListView.builder |
| FR-03 | Edit a task |
| FR-04 | Delete a task, after a confirm dialog |
| FR-05 | Tick or untick a task as completed |
| FR-06 | Real-time updates with a Firestore Stream and StreamBuilder |
| FR-07 | Success and error messages (SnackBar) |
| FR-08 | Sign up (name, email, password, confirm password) |
| FR-09 | Log in and stay logged in |
| FR-10 | Send a password reset email |
| FR-11 | Profile: name, email, total, active and completed counts |
| FR-12 | Log out, after a confirm dialog |
| FR-13 | Search active tasks in real time by title, description, category, or priority |
| FR-14 | Tasks support an optional due date, priority, and optional category, saved to Firestore |

## Completing a Task
Ticking sets isCompleted to true. The task moves to the Completed tab, where the title is struck
through. Unticking moves it back. Unfinished tasks stay in the Tasks tab until ticked or deleted.
Cards show "Added today", "Added yesterday" or "Added Dec 22" from createdAt.
Tasks may also have an optional due date and category. Priority is Low, Medium, or High, and
defaults to Medium. Editing a task preserves its creation date and updates its task details.
The Tasks tab search filters the live active-task list by title, description, category, or
priority without changing the Firestore stream.

## Data Model
Path: `users/{uid}/tasks/{taskId}`

| Field | Type | Notes |
|-------|------|-------|
| title | String | Required |
| description | String | Empty string if not given |
| isCompleted | bool | Default false |
| createdAt | Timestamp | Server timestamp, not changed on edit |
| dueDate | Timestamp or null | Optional due date |
| priority | String | `low`, `medium`, or `high`; defaults to `medium` |
| category | String | Optional; empty string when omitted |

The task id is the document ID. The user's name is the Firebase Auth displayName.

## Flow
- Splash (about 2 seconds): logged in goes to Tasks, otherwise Login.
- Bottom navigation: Tasks, Completed, Profile.
- Login links to Sign up and Forgot password.
- Tasks: + opens New Task, tap a task to edit.
- Forgot password: show a "Reset email sent" SnackBar and return to Login.

## Out of Scope
Settings, notifications, reminders, repeating tasks, social login, photo upload.

## Done When
All requirements work on a device, two users cannot see each other's tasks,
`flutter analyze` is clean, README is written, project is cleaned and zipped.

# Design

Follow the Google Stitch screens. Material 3, light theme. The shared tokens below are taken from
the selected HTML references.

## Colors
| Token | Hex |
|-------|-----|
| primary | #853EFE |
| on-primary | #FFFFFF |
| primary-soft | #E9E4FF |
| secondary | #F49900 |
| on-secondary | #221D35 |
| secondary-soft | #FCE5C4 |
| tertiary | #00A3DD |
| on-tertiary | #313131 |
| tertiary-soft | #D4F1FC |
| background | #F6F5FF |
| surface | #FEFEFF |
| surface-2 | #EEEBFF |
| ink / on-background | #221D35 |
| ink-2 / text-secondary | #5F5B6E |
| line | #DDDAEB |
| inverse | #2F2054 |
| success | #217B44 |
| on-success | #FFFFFF |
| warning | #AB6C00 |
| on-warning | #0D0D0D |
| danger | #BE423F |
| on-danger | #FFFFFF |
| dialog barrier | #221D35 at 50% |

## Style
- Display and headline font: Bricolage Grotesque (700/800); title, body and label font: Plus Jakarta Sans (500/600/700), via `google_fonts`
- Radius: cards 24, inputs 16, small controls 10, large accents 20, pills 999
- Cards, inputs and outlined controls: 2px dark ink outline
- Cards and buttons: solid dark bottom shadow, offset 3, no blur; compact controls use offset 2
- Buttons: full pill shape
- Spacing: page margin 20; gutters 4, 8, 12, 16 and 20; section spacing 24

## Screens
Splash, Login, Sign Up, Forgot Password, Tasks, Completed, Tasks Empty, New Task, Edit Task,
Profile, Loading state, Error state, Delete Task dialog, Log Out dialog.
Loading and Error are states inside the list, not separate routes. Bottom navigation appears only
on Tasks, Completed and Profile. New and Edit Task are full screens with a back button.

## Details
- Splash: centered `splash_illustration.jpg` in a dark outlined, rounded frame with a bottom shadow; below it show "My Tasks", "One thing at a time.", "Powered by Firebase Cloud Firestore", and three colored dots that pulse in sequence as a loading indicator, not a connection-status claim. Keep the existing authentication routing and minimum display duration.
- Bottom navigation: Tasks, Completed, Profile, in a rounded outlined bar.
- Tasks home header: signed-in user's initials avatar, time-appropriate greeting, "Active Tasks" title, current date, and active-task count remaining.
- Profile: short left-aligned yellow accent underline, large circular default "N" avatar overlapping the banner, name and email below, and a white outlined Log out button.
- Tasks home: rounded outlined search field with a leading search icon and clear action; filter active tasks by title, description, category, or priority.
- Task card: checkbox, title, one-line description, optional due date, priority and category, "Added ..." line, round delete button.
- New and Edit Task: optional due date picker, Low/Medium/High priority selector (Medium by default), and optional category field.
- Show the static notification bell icon on Tasks, Completed, Profile, New Task, and Edit Task screens; it has no action or push-notification behavior. Do not add Cancel Sync controls.
- Completed task: title struck through, secondary color.
- Add button: round, bottom right, +, color #F49900, Tasks tab only.
- New and Edit Task: back button and main action; no bottom navigation.
- Also needed in code: loading spinners and a list error state with Retry.

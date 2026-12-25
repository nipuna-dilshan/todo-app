# Design

Follow the Google Stitch screens. Material 3, light theme.
Hex values are estimates from a screenshot; replace with the Stitch values if different.

## Colors
| Token | Hex |
|-------|-----|
| primary | #7C42F5 |
| background | #F6F4FE |
| surface | #FFFFFF |
| outline and text | #221C35 |
| textSecondary | #6B6680 |
| danger | #A94442 |
| success | #2E7D32 |
| dialog barrier | #221C35 at 50% |

## Style
- Font: Plus Jakarta Sans (google_fonts), bold headings
- Cards and inputs: radius 16, 1.5px dark outline
- Cards and buttons: solid dark bottom shadow, offset 3, no blur
- Buttons: full pill shape
- Screen padding 20, gap between cards 12

## Screens
Splash, Login, Sign Up, Forgot Password, Tasks, Completed, Tasks Empty, New Task, Edit Task,
Profile, Loading state, Error state, Delete Task dialog, Log Out dialog.
Loading and Error are states inside the list, not separate routes.

## Details
- Tasks header: avatar (initial letter), greeting by time of day, name, date, "n remaining".
- Bottom navigation: Tasks, Completed, Profile, in a rounded outlined bar.
- No bell icons, search bar, due date, priority or category.
- Task card: checkbox, title, one-line description, "Added ..." line, round delete button.
- Completed task: title struck through, secondary color.
- Add button: round, bottom right, +, color #E89B35, Tasks tab only.
- New and Edit Task: main button and a Cancel text button.
- Also needed in code: loading spinners and a list error state with Retry.

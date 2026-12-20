# Quadrilibrium

**MIDNIGHT AURORA — Balance in the Dark**

A Flutter-based student productivity and wellbeing app that brings academics, physical fitness, sleep, and mental wellbeing tracking into one focused experience.

---

## Problem Addressed

Students often juggle separate apps for study planning, focus timers, flashcards, workouts, hydration, nutrition, sleep schedules, and reflective exercises. Switching across disconnected tools makes it difficult to spot weekly habits without feeling overwhelmed. **Quadrilibrium** unifies these four life dimensions into one calm, dark-mode interface while keeping each dimension's metrics, units, and reference ranges transparently separate.

> **Wellbeing safeguards:** Quadrilibrium does not calculate or display an arbitrary composite health score. Each dimension uses its own unit and scale. WHO-5 (0–100, 14-day recall) is a screening check-in instrument, not a clinical diagnosis. Prototype values are clearly labeled as illustrative sample data.

---

## Application Dimensions & Features

1. **Authentication & App Shell**
   - Welcome, Login, Register, and Register Success flows with input validation, show/hide password controls, and inline error feedback (local development mode; no remote server).
   - Persistent 4-tab bottom navigation (`Home`, `Progress`, `Trophies`, `Settings`).
2. **Home Dashboard & Analytics (`Progress`)**
   - Home displays a four-segment Quadrilibrium ring (`4 DIMENSIONS TRACKED`), 2×2 dimension cards with explicit weekly units, and a streak / average sleep / trophies summary bar.
   - Analytics renders four separate `fl_chart` metric cards on independent axes: Academics focus minutes (`0–180 min/day`), Physical Fitness moderate activity (`0–60 min/day`, WHO adult `150–300 min/week` reference), Mental Wellbeing (`WHO-5 0–100`, `<50` follow-up reference line), and Sleep duration (`0–10 h/night`, adult `≥7 h` reference line).
3. **Academics**
   - Schedule Generator & New Task (task types, deadline picker, duration, completion toggle, delete).
   - Pomodoro Timer (real countdown, Play/Pause/Reset, session logging, Randomizer Music Player).
   - Bluttering Sheet (timed recall writing editor that locks read-only on expiry) & Saved Sheets.
   - Study Flashcards (subject decks, Add Subject, interactive flip-card viewer, New Flashcard).
4. **Physical Fitness**
   - Workouts & Stretches (category filter chips) and Workout Detail (interactive exercise checklist & completion tracking).
   - Water Intake (circular progress ring, glass count, millilitre total, 8-glass visual indicator, `+ Add Glass (250 ml)`).
   - Diet Intake (Carbohydrates, Protein, Fats progress bars & meal log) and Add Meal (food selection + Small/Medium/Large serving sizes).
5. **Sleep**
   - Sleep Tracker (bedtime & wake-up pickers with accurate midnight-crossing duration calculation) and Sleep History timeline.
6. **Mental Wellbeing**
   - Meditation timer (concentric glowing rings, Play/Pause/Reset/Stop).
   - Breathing Exercises (`Inhale 4s · Hold 4s · Exhale 4s · Rest 2s` animated orb respecting Reduced Motion).
   - Thought Reframer, Add Thought Card (Stressful Thought, Thinking Trap, Realistic Counter-Statement), and View Thought Card with delete confirmation.
7. **Trophy Room & Settings**
   - Trophy Room separating Unlocked and Locked achievements with live progress.
   - Settings with profile icon picker, name editor, Reduced Motion toggle, Reset All Progress confirmation dialog, Sign Out confirmation dialog, and UI states reference sheet.

---

## Technology Stack

- **Framework:** Flutter `3.47.5` (stable) / Dart `3.13.4`
- **Routing:** `go_router`
- **Typography & Icons:** `google_fonts` (Manrope), `lucide_icons_flutter`
- **Charts & Animation:** `fl_chart`, `lottie`
- **State Management:** `flutter_riverpod` (`TasksNotifier` / `tasksProvider` & `themeModeProvider`) + Flutter `ChangeNotifier` (`AppStateScope`)

---

## Project Folder Structure

```text
quadrilibrium/
├── AGENTS.md                   # Google Antigravity workspace instructions
├── README.md                   # Project overview & setup
├── pubspec.yaml                # Dependencies & Flutter configuration
├── pubspec.lock                # Locked dependency versions
├── analysis_options.yaml       # Dart/Flutter lint configuration
├── lib/                        # Flutter source code (all 31+ screens implemented)
│   ├── main.dart               # App entry point
│   ├── app/                    # App shell, Midnight Aurora theme tokens, GoRouter
│   ├── core/                   # Constants, validators, date/time & analytics calculators
│   ├── data/                   # Typed immutable models, repositories, sample data
│   └── presentation/           # Screens, ChangeNotifier view models, shared widgets
├── assets/                     # Original branding artwork used to generate platform assets
├── design/                     # Canonical Figma design references (not bundled at runtime)
│   ├── README.md               # Guide to canonical design assets
│   ├── SCREEN_MANIFEST.csv     # 34-screen index mapped to Flutter files & Figma
│   ├── screens/                # Latest 6 PNG reference strips (all 34 screens)
│   ├── contact_sheets/         # Numbered contact sheets (01–34)
│   ├── exports/                # Combined 34-page PDF snapshot
│   └── source/                 # Original CS 442 lab brief PDF
├── project-docs/               # Canonical documentation (PRD, ARCHITECTURE, DESIGN, RULES, audits, implementation)
├── test/                       # 8 unit tests and 13 widget tests (including responsive widths)
└── integration_test/           # Planned end-to-end test scenarios (none automated yet)
```

---

## Setup & Running Locally

### Prerequisites

- Flutter SDK `3.47.5` (or compatible Dart `^3.13.4`)
- Google Chrome (for web testing) or Android Studio / Android SDK (for Android builds)

### Install Dependencies

```powershell
flutter pub get
```

### Run the Application

```powershell
flutter run -d chrome
```

### Run Quality Checks & Tests

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter test --coverage
dart run tool/coverage_summary.dart
flutter build web --release
```

---

## App identity and platform branding

The provided Quadrilibrium artwork is wired into Android adaptive/legacy icons, iOS/macOS icon sets, Windows ICO and web/PWA icons. Display names and platform identifiers use the Calipha namespace instead of the Flutter template defaults. Android and macOS have the outbound network permission/entitlement required for the `google_fonts` Manrope runtime fetch.

## Local GitHub handoff

The ZIP intentionally excludes `.git`. To apply this package to an existing clean clone of `Calipha-Rayyan/Quadrilibrium-App`, follow [LOCAL_COMMIT_AND_PUSH.md](LOCAL_COMMIT_AND_PUSH.md). Its PowerShell helper checks the repository, fast-forwards `main`, creates a conventional commit and pushes without force. See [HANDOFF_AUDIT.md](HANDOFF_AUDIT.md) for the exact changes and validation limits.

## Design References

- **Figma (Editable Source of Truth):** [Quadrilibrium — Midnight Aurora](https://www.figma.com/design/QkraTB0LealCtQFcPzlaNt/Quadrilibrium)
- **Canonical Local Exports:** [design/README.md](design/README.md) and [design/SCREEN_MANIFEST.csv](design/SCREEN_MANIFEST.csv)

---

## Architecture (Events & Layout Polish Lab)

- **Task Model (`lib/data/models/task_model.dart`):** `TaskModel` stores `id`, `title`, `type` (`TaskType`: Assignment, Quiz, Project, Exam), `deadlineLabel`, `durationMinutes`, `description`, `isCompleted`, and `isFavourite`.
- **Centralized State (`lib/presentation/providers/tasks_provider.dart`):** `TasksNotifier extends Notifier<List<TaskModel>>` and `tasksProvider` hold the single shared in-memory task list. All mutations (`addTask`, `updateTask`, `toggleTask`, `toggleFavourite`, `removeTask`, `restoreTask`, `resetAll`) produce a new immutable list (`state = [...]`) so every watching widget rebuilds automatically.
- **ProviderScope (`lib/main.dart`):** Wraps `QuadrilibriumApp` once at the application root. Widgets read reactive state with `ref.watch(tasksProvider)` and trigger actions in event handlers with `ref.read(tasksProvider.notifier)`.
- **Navigation by ID (`lib/app/router.dart`):** `GoRouter` defines `/academics/task/:id` (`TaskDetailScreen`) and `/academics/task/:id/edit` (`NewTaskScreen(taskId: ...)`). Home and Schedule Generator pass the real `task.id` (`RouteNames.taskDetailPath(task.id)`). Missing or deleted IDs render `"Task not found"` gracefully.
- **In-Memory Data:** Task data lives in memory only for this lab (no Drift, SQLite, or Firestore). Restarting the app resets the list to the initial sample tasks.

---

## Events (Event Map)

| Screen | User action | Expected application response | Status |
|---|---|---|---|
| Welcome | Tap **Log In** | Navigates to `/login` | Done |
| Welcome | Tap **Create Account** | Navigates to `/register` | Done |
| Login | Submit invalid email or <8 char password | Displays inline validation error under field | Done |
| Login | Submit valid prototype credentials | Navigates to `/home` (`context.go`) | Done |
| Register | Submit empty/mismatched fields | Displays inline validation errors | Done |
| Register | Submit valid registration form | Navigates to `/register-success` | Done |
| Home Dashboard | Tap **+** (FAB or header icon) | Opens `/academics/new-task` | Done |
| Home Dashboard | Type in Search field | Filters task grid by title, type, or notes | Done |
| Home Dashboard | Tap Filter chip (`All`/`Active`/`Done`/`Favourites`) | Filters displayed tasks | Done |
| Home Dashboard | Tap complete circle icon on task card | Toggles completion via `tasksProvider` | Done |
| Home Dashboard | Tap star icon on task card | Toggles favourite via `tasksProvider` | Done |
| Home Dashboard | Swipe task card left (`Dismissible`) | Removes task and shows Undo `SnackBarAction` | Done |
| Home Dashboard | Tap Undo on delete SnackBar | Restores deleted task via `restoreTask` | Done |
| Home Dashboard | Tap a task card | Opens `/academics/task/:id` for that exact task | Done |
| Home Dashboard | Tap any of the 4 Dimension Cards | Pushes `/academics`, `/fitness`, `/mental`, or `/sleep` | Done |
| New Task / Edit Task | Tap Save with empty title | Shows `"Please enter a title"`, stays on screen | Done |
| New Task / Edit Task | Tap Save with valid title | Adds/updates task, shows `"Saved"`, pops back | Done |
| New Task / Edit Task | Tap Deadline field | Opens `showDatePicker` and updates field | Done |
| Task Detail | Tap **Mark as Completed / In Progress** | Toggles completion and updates Home | Done |
| Task Detail | Tap Star icon | Toggles favourite status | Done |
| Task Detail | Tap Pencil (Edit) icon | Opens pre-filled Edit Task form | Done |
| Task Detail | Tap Trash (Delete) -> Cancel | Closes dialog, keeps task unchanged | Done |
| Task Detail | Tap Trash (Delete) -> Confirm | Pops Detail screen, removes task, updates Home | Done |
| Academics | Tap feature cards | Opens Schedule, Pomodoro, Bluttering, or Flashcards | Done |
| Schedule Generator | Tap task card / toggle / delete / Add Task | Opens Detail, toggles, deletes with Undo, or opens New Task | Done |
| Pomodoro Timer | Tap Play / Pause / Reset / Music Randomizer | Starts/pauses/resets timer safely and cycles track | Done |
| Progress (Analytics) | Scroll dimension charts | Displays 4 independent `fl_chart` cards | Done |
| Trophy Room | Scroll Unlocked / Locked sections | Displays live achievement progress | Done |
| Settings | Toggle **Dark theme** switch | Switches `themeModeProvider` between Dark and Light | Done |
| Settings | Toggle **Reduced motion** switch | Updates animation duration preference | Done |
| Settings | Tap **Reset All Progress** -> Confirm | Resets dimensions, trophies, and `tasksProvider` | Done |
| Settings | Tap **Sign Out** -> Confirm | Signs out and navigates to `/` (`Welcome`) | Done |

---

## Layout

### Layout Checklist

- [x] Consistent `AppHeader` / back navigation across screens
- [x] Spacing tokens `8`, `16`, and `24` (`Gap.s`, `Gap.m`, `Gap.l` in `lib/app/spacing.dart`)
- [x] Typography uses `Theme.of(context).textTheme`
- [x] Zero overflow stripes verified at `360px`, `600px`, and `1000px`
- [x] Forms wrapped in `SingleChildScrollView` so the keyboard never hides fields
- [x] Touch targets ≥ 44–48 px
- [x] Accessible contrast in both Midnight Aurora (Dark) and Porcelain Plum (Light) themes
- [x] Shared widgets (`ScreenBody`, `AuroraScaffold`, `AppCard`, `PrimaryButton`, `SecondaryButton`, `EmptyState`)
- [x] Empty states (`"Nothing here yet. Tap + to add one."`, `"No tasks match your search."`, `"Task not found"`)
- [x] Responsive Home task grid (`1` col ≤ 600 px, `2` cols > 600 px, `3` cols > 900 px)

### Widget-test viewport coverage

The suite includes a responsive viewport test for **360 px**, **600 px**, and **1000 px**. These are source-level test cases; rerun the suite locally before reporting a fresh pass. The current flow tests cover:
- `HomeDashboardScreen`
- `NewTaskScreen`
- `TaskDetailScreen`
- `LoginScreen`
- `SettingsScreen`
- `ScheduleGeneratorScreen`

---

## Development Status

- **Implemented prototype scope:** 34 screen-manifest entries, GoRouter navigation, Midnight Aurora/Porcelain Plum themes, interactive timers, forms, charts, feature flows and responsive layouts.
- **Existing automated tests:** 8 unit tests and 13 widget tests are present in `test/`. Historical development notes recorded a 14-test pass on an earlier snapshot; the current 21-test suite must be rerun locally before claiming a fresh pass.
- **Verification status for this handoff:** Flutter/Dart were not available in the editing environment, so no new analyzer, test, coverage or release-build result is claimed.
- **Platform status:** Android builds require a configured Android SDK. Release builds currently use debug signing and are suitable for local demonstration only, not app-store distribution.
- See [project-docs/implementation/IMPLEMENTATION_REPORT.md](project-docs/implementation/IMPLEMENTATION_REPORT.md) for full details.

---

## Contribution Workflow

1. Read `AGENTS.md`, `project-docs/ARCHITECTURE.md`, `project-docs/DESIGN.md`, and `project-docs/RULES.md`.
2. Make focused changes following Conventional Commits (`feat:`, `fix:`, `docs:`, `design:`, `test:`, `chore:`).
3. On Windows PowerShell, run `./tool/quality_check.ps1` before pushing; it runs formatting, analysis, tests, coverage and a web release build. Fix any reported failure rather than treating the script itself as proof of success.
4. Preserve wellbeing safeguards and never commit secrets, `.env` files, or keystores.
5. Use [LOCAL_COMMIT_AND_PUSH.md](LOCAL_COMMIT_AND_PUSH.md) when applying the prepared handoff to an existing clone.

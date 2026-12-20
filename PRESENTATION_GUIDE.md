# Quadrilibrium — Presentation Guide

**Project:** Student Productivity Tracker  
**Theme:** Midnight Aurora / Porcelain Plum  
**Presentation date:** 21 December 2026

## 1. Opening (30 seconds)

Quadrilibrium is a student productivity and wellbeing app. It brings academics, physical fitness, sleep and mental wellbeing into one interface, while keeping each dimension's measurement and units separate. The app avoids inventing a single combined health score.

## 2. Recommended live demo (5–7 minutes)

1. **Welcome and Login:** show the branded welcome screen and local prototype validation. State clearly that authentication is a demonstration flow, not a production account service.
2. **Home Dashboard:** explain the four dimensions and the task cards. Show the search field and task filters.
3. **Task workflow:** create a task with a title, type and deadline; open its detail page; mark it complete/favourite; edit it; then demonstrate delete confirmation and Undo.
4. **Academics:** show Schedule Generator, the Pomodoro countdown with pause/reset, timed Bluttering Sheet and subject flashcards.
5. **Physical Fitness:** show workout checklist, water intake and meal logging.
6. **Sleep:** show bedtime/wake-up selection and the sleep-history timeline.
7. **Mental Wellbeing:** show meditation, breathing, and thought reframing. Explain that these are self-reflection tools, not clinical assessments.
8. **Progress and Trophies:** show four separate chart cards, reference lines and unlocked/locked achievements.
9. **Settings:** show theme and reduced-motion controls.

## 3. Architecture explanation

- Flutter provides the cross-platform UI.
- GoRouter manages navigation and task detail routes use stable task IDs.
- Riverpod manages the Home/task state, while the other feature areas use ChangeNotifier view models grouped in AppState.
- Shared theme tokens, form widgets, headers, cards and navigation components keep the screens consistent.

## 4. Be precise about current limitations

- Login/register are local prototype flows; there is no production authentication server.
- Feature records are in-memory/sample data. This handoff deliberately does not modify the data layer or claim persistence.
- WHO-5 is described as a screening/check-in instrument, not a diagnosis.
- Android local demonstration builds use debug signing. Configure a protected release key before distribution.

## 5. Testing evidence

The source contains 8 unit tests and 13 widget tests. Run the current suite on the development machine before the presentation and capture the actual terminal output:

```powershell
flutter pub get
dart format lib test tool
flutter analyze
flutter test
flutter test --coverage
dart run tool/coverage_summary.dart
flutter run -d chrome
```

The editing environment used for this handoff did not contain the Flutter/Dart SDK, so it could not produce fresh test/analyzer/build results. Do not describe those commands as already passed.

## 6. Common questions

**Why four dimensions instead of one score?**  
Academic focus minutes, activity minutes, sleep hours and wellbeing responses are different measures. Adding them into one number would imply a meaningful scale that the app has not validated.

**Is Login production-ready?**  
No. It is a local UI prototype used to demonstrate form validation and navigation.

**Does the app persist data?**  
Not in the current prototype. Do not claim that it does.

**How were tests designed?**  
Pure calculations and validators have unit tests; navigation and interactions have widget tests. This follows the Week 15 approach of fast tests that do not require a physical phone or network.

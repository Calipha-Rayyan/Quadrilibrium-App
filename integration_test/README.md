# Integration Test Scope

No automated integration tests are currently checked in. The existing automated suite is unit and widget level (`test/`).

Future integration coverage should exercise the main user journeys on a real or hosted Flutter target:

1. Welcome → Login/Register → Home navigation.
2. Add task → Home → task detail → edit → delete/Undo.
3. Main tabs and cross-dimension navigation.
4. App lifecycle and persistence only after a real persistence layer is implemented.

Do not report integration testing as complete until executable tests are added and run.

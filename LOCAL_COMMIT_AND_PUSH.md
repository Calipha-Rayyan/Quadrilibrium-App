# Apply this handoff to your existing GitHub clone

This ZIP is a clean, updated source package. It intentionally does not contain a `.git` directory, so it cannot replace your repository history or accidentally create an unrelated branch.

## Recommended safe method (Windows PowerShell)

1. Extract this ZIP to a separate folder, for example `D:\Downloads\Quadrilibrium_Presentation_Ready`.
2. Make sure your existing clone is clean and is on `main`:

   ```powershell
   cd D:\Projects\Quadrilibrium-App
   git status
   git switch main
   git pull --ff-only origin main
   ```

3. Run the included helper from the extracted package. It validates the repository URL, checks for uncommitted work, fast-forwards `main`, overlays the prepared files without touching `.git` or generated build folders, checks the diff, creates a meaningful commit and pushes without force:

   ```powershell
   powershell -ExecutionPolicy Bypass -File "D:\Downloads\Quadrilibrium_Presentation_Ready\LOCAL_COMMIT_AND_PUSH.ps1" -RepoPath "D:\Projects\Quadrilibrium-App"
   ```

4. To create the commit locally but push manually, add `-CommitOnly`:

   ```powershell
   powershell -ExecutionPolicy Bypass -File "D:\Downloads\Quadrilibrium_Presentation_Ready\LOCAL_COMMIT_AND_PUSH.ps1" -RepoPath "D:\Projects\Quadrilibrium-App" -CommitOnly
   git -C D:\Projects\Quadrilibrium-App push origin main
   ```

The helper will stop rather than overwrite a dirty checkout, use the wrong repository, force-push or continue after a failed fast-forward. It does not delete files that are present only in your clone.

## After applying the files

Run from the project root:

```powershell
flutter pub get
./tool/quality_check.ps1
```

The quality script runs Dart formatting, Flutter analysis, tests, coverage, the coverage summary and a web release build. Review every reported failure. Android emulator/device builds additionally require a working Android SDK.

## Data-layer scope

The data layer was intentionally left unchanged for this handoff. No task persistence or database migration is included.

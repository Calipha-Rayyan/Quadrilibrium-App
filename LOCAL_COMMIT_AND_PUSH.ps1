[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$RepoPath,

    [switch]$CommitOnly
)

$ErrorActionPreference = 'Stop'
$packageRoot = (Resolve-Path -LiteralPath $PSScriptRoot).Path
$repoRootOutput = & git -C $RepoPath rev-parse --show-toplevel 2>$null
if ($LASTEXITCODE -ne 0 -or -not $repoRootOutput) {
    throw "RepoPath is not a Git repository: $RepoPath"
}
$repoRoot = (Resolve-Path -LiteralPath ($repoRootOutput | Select-Object -First 1)).Path

if ($repoRoot -eq $packageRoot) {
    throw 'Extract this package separately. RepoPath must point to your existing GitHub clone.'
}

$branch = (& git -C $repoRoot branch --show-current).Trim()
if ($LASTEXITCODE -ne 0 -or $branch -ne 'main') {
    throw "Expected your local checkout to be on 'main'; current branch is '$branch'."
}

$origin = (& git -C $repoRoot remote get-url origin).Trim()
if ($LASTEXITCODE -ne 0 -or $origin -notmatch 'github\.com[:/]Calipha-Rayyan/Quadrilibrium-App(\.git)?$') {
    throw "Origin does not point to Calipha-Rayyan/Quadrilibrium-App: $origin"
}

$beforePull = & git -C $repoRoot status --porcelain
if ($LASTEXITCODE -ne 0) { throw 'Could not inspect Git status.' }
if ($beforePull) {
    throw 'Your clone has uncommitted changes. Commit or stash them, then run this helper again.'
}

Write-Host 'Updating the local main branch with a fast-forward only...' -ForegroundColor Cyan
& git -C $repoRoot pull --ff-only origin main
if ($LASTEXITCODE -ne 0) {
    throw 'Could not fast-forward from origin/main. No project files were copied.'
}

Write-Host 'Copying the prepared project over your existing clone...' -ForegroundColor Cyan
$excludeDirs = @('.git', '.dart_tool', 'build', 'coverage', '.idea', '.vscode')
$excludeFiles = @('*.iml', 'android/local.properties', 'ios/Flutter/Generated.xcconfig', 'ios/Flutter/flutter_export_environment.sh')
$robocopyArgs = @($packageRoot, $repoRoot, '/E', '/R:2', '/W:1', '/COPY:DAT', '/DCOPY:DAT')
if ($excludeDirs.Count -gt 0) { $robocopyArgs += '/XD'; $robocopyArgs += $excludeDirs }
if ($excludeFiles.Count -gt 0) { $robocopyArgs += '/XF'; $robocopyArgs += $excludeFiles }
& robocopy @robocopyArgs
$copyCode = $LASTEXITCODE
if ($copyCode -ge 8) {
    throw "Robocopy failed with exit code $copyCode. Review the copy output before continuing."
}

& git -C $repoRoot diff --check
if ($LASTEXITCODE -ne 0) { throw 'Whitespace/conflict-marker check failed. Review git diff before committing.' }

& git -C $repoRoot add -A
if ($LASTEXITCODE -ne 0) { throw 'git add failed.' }
& git -C $repoRoot diff --cached --check
if ($LASTEXITCODE -ne 0) { throw 'Staged diff check failed.' }
& git -C $repoRoot diff --cached --stat

$staged = & git -C $repoRoot diff --cached --name-only
if (-not $staged) {
    Write-Host 'No changes to commit; your clone already matches this package.' -ForegroundColor Yellow
    exit 0
}

$message = 'fix: polish Quadrilibrium platform branding and presentation readiness'
& git -C $repoRoot commit -m $message
if ($LASTEXITCODE -ne 0) { throw 'Commit failed. Changes remain staged for review.' }

if ($CommitOnly) {
    Write-Host 'Local commit created. Push it later with: git push origin main' -ForegroundColor Green
    exit 0
}

Write-Host 'Pushing the new commit to origin/main (no force push)...' -ForegroundColor Cyan
& git -C $repoRoot push origin main
if ($LASTEXITCODE -ne 0) {
    throw 'Push failed, but the local commit is preserved. Review the message and run: git push origin main'
}
Write-Host 'Commit created and pushed successfully.' -ForegroundColor Green

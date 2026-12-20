$ErrorActionPreference = 'Continue'
$steps = @(
    @{ Name = 'Install locked dependencies'; Command = 'flutter'; Arguments = @('pub', 'get') },
    @{ Name = 'Format Dart source'; Command = 'dart'; Arguments = @('format', 'lib', 'test', 'tool') },
    @{ Name = 'Flutter static analysis'; Command = 'flutter'; Arguments = @('analyze') },
    @{ Name = 'Flutter tests'; Command = 'flutter'; Arguments = @('test') },
    @{ Name = 'Flutter coverage'; Command = 'flutter'; Arguments = @('test', '--coverage') },
    @{ Name = 'Coverage summary'; Command = 'dart'; Arguments = @('run', 'tool/coverage_summary.dart') },
    @{ Name = 'Web release build'; Command = 'flutter'; Arguments = @('build', 'web', '--release') }
)

$results = @()
foreach ($step in $steps) {
    Write-Host "`n=== $($step.Name) ===" -ForegroundColor Cyan
    $commandPath = Get-Command $step.Command -ErrorAction SilentlyContinue
    if (-not $commandPath) {
        Write-Host "Missing command: $($step.Command)" -ForegroundColor Red
        $code = 127
    } else {
        $cmdArgs = $step.Arguments
        & $step.Command @cmdArgs
        $code = $LASTEXITCODE
        if ($null -eq $code) { $code = 0 }
    }
    $results += [pscustomobject]@{
        Check = $step.Name
        ExitCode = $code
        Result = if ($code -eq 0) { 'PASS' } else { 'FAIL' }
    }
}

Write-Host "`n=== Quality summary ===" -ForegroundColor Cyan
$results | Format-Table -AutoSize
if (($results | Where-Object { $_.ExitCode -ne 0 }).Count -gt 0) {
    exit 1
}
exit 0

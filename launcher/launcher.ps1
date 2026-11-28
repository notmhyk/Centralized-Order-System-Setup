# Hidden launcher for start.bat
# Runs start.bat completely hidden, captures stdout+stderr to launcher/last-run.log,
# and opens a visible cmd /k window ONLY if start.bat exits with a non-zero exit code.

$LauncherDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent $LauncherDir
$StartBat    = Join-Path $ProjectRoot "start.bat"
$LogFile     = Join-Path $LauncherDir "last-run.log"

if (-not (Test-Path -LiteralPath $StartBat)) {
    $missingCmd = '/k "echo [ERROR] Could not find start.bat at: {0} & echo."' -f $StartBat
    Start-Process -FilePath "cmd.exe" -ArgumentList $missingCmd -WorkingDirectory $ProjectRoot
    exit 1
}

# Wrap the entire command in outer quotes so cmd.exe /c preserves inner quotes around paths with spaces
$cmdArgs = '/c "call "{0}" > "{1}" 2>&1"' -f $StartBat, $LogFile

$proc = Start-Process -FilePath "cmd.exe" `
    -ArgumentList $cmdArgs `
    -WorkingDirectory $ProjectRoot `
    -WindowStyle Hidden `
    -PassThru `
    -Wait

$exitCode = $proc.ExitCode

if ($exitCode -ne 0) {
    $errCmd = '/k "echo =================================================================== & echo  [ERROR] start.bat exited with code {0} & echo  Log: {1} & echo =================================================================== & echo. & type "{1}" & echo."' -f $exitCode, $LogFile
    Start-Process -FilePath "cmd.exe" `
        -ArgumentList $errCmd `
        -WorkingDirectory $ProjectRoot
}

exit $exitCode

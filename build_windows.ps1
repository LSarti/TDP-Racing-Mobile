[CmdletBinding()]
param(
    [switch]$SkipTests,
    [switch]$SkipAnalyze
)

$ErrorActionPreference = 'Stop'
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$DistRoot = Join-Path $ProjectRoot 'dist'
$ReleaseName = 'TDP-Racing-Next-2.2.10-windows-x64'
$ReleaseRoot = Join-Path $DistRoot $ReleaseName
$LogRoot = Join-Path $ProjectRoot 'logs'
$LogFile = Join-Path $LogRoot 'build-windows.log'
$TestLog = Join-Path $LogRoot 'flutter-test.log'

New-Item -ItemType Directory -Force -Path $LogRoot | Out-Null
New-Item -ItemType Directory -Force -Path $DistRoot | Out-Null
Start-Transcript -Path $LogFile -Append | Out-Null

function Invoke-Checked {
    param(
        [Parameter(Mandatory = $true)][string]$Command,
        [Parameter(Mandatory = $true)][string[]]$Arguments,
        [switch]$AllowFailure
    )

    Write-Host "`n> $Command $($Arguments -join ' ')" -ForegroundColor Cyan
    & $Command @Arguments
    $exitCode = $LASTEXITCODE
    if ($null -eq $exitCode) { $exitCode = 0 }

    if ($exitCode -ne 0 -and -not $AllowFailure) {
        throw "Command failed with exit code $exitCode : $Command $($Arguments -join ' ')"
    }
    return $exitCode
}

try {
    Set-Location $ProjectRoot

    if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
        throw 'Flutter was not found in PATH. Install the Flutter SDK and add flutter\bin to PATH.'
    }
    # Resolve the Dart SDK bundled with the exact Flutter installation found in PATH.
    # Calling dart.bat can re-enter Flutter's engine-version bootstrap and fail when
    # FLUTTER_ROOT or PATH contains a stale SDK location. Calling dart.exe directly
    # avoids that launcher path and guarantees Dart/Flutter version alignment.
    $FlutterCommand = Get-Command flutter -ErrorAction Stop
    $FlutterCommandPath = $FlutterCommand.Source
    if ([string]::IsNullOrWhiteSpace($FlutterCommandPath)) {
        throw 'Could not resolve the flutter.bat path. Check the Flutter PATH entry.'
    }
    $FlutterBin = Split-Path -Parent $FlutterCommandPath
    $FlutterRoot = Split-Path -Parent $FlutterBin
    $DartExe = Join-Path $FlutterRoot 'bin\cache\dart-sdk\bin\dart.exe'
    if (-not (Test-Path -LiteralPath $DartExe)) {
        throw "The Dart executable bundled with Flutter was not found: $DartExe. Run flutter doctor and flutter precache."
    }
    # Align all tooling with the Flutter SDK resolved above, even if a stale
    # FLUTTER_ROOT variable was configured globally on this PC.
    $env:FLUTTER_ROOT = $FlutterRoot
    $env:Path = "$FlutterBin;$env:Path"
    $dartVersionOutput = (& $DartExe --version 2>&1 | Out-String)
    if ($LASTEXITCODE -ne 0) {
        throw "The Dart executable bundled with Flutter could not start: $DartExe`n$dartVersionOutput"
    }
    Write-Host "Using Flutter root: $FlutterRoot" -ForegroundColor DarkCyan
    Write-Host "Using bundled Dart: $DartExe ($($dartVersionOutput.Trim()))" -ForegroundColor DarkCyan

    $versionOutput = (& flutter --version 2>&1 | Out-String)
    if ($LASTEXITCODE -ne 0) {
        throw "Unable to read Flutter version: $versionOutput"
    }
    if ($versionOutput -notmatch 'Flutter\s+(\d+)\.(\d+)\.(\d+)') {
        throw "Unable to identify Flutter version. Output: $versionOutput"
    }

    $flutterVersion = [version]::new([string]::Format('{0}.{1}.{2}', $Matches[1], $Matches[2], $Matches[3]))
    if ($flutterVersion -lt [version]'3.50.0') {
        throw "Flutter 3.50.0 or newer is required. Found: $flutterVersion"
    }

    Write-Host "TDP Racing Next 2.2.10 - Windows x64 build (Flutter $flutterVersion)" -ForegroundColor Green
    Invoke-Checked -Command 'flutter' -Arguments @('config', '--enable-windows-desktop') | Out-Null

    # Generate the native Windows runner only when it is missing.
    $WindowsCmake = Join-Path $ProjectRoot 'windows\CMakeLists.txt'
    if (-not (Test-Path $WindowsCmake)) {
        Invoke-Checked -Command 'flutter' -Arguments @('create', '--project-name=tdp_racing_next', '--platforms=windows', '.') | Out-Null
    }

    # Apply the app icon if the generated runner resources folder exists.
    $IconSource = Join-Path $ProjectRoot 'assets\branding\app_icon.ico'
    $IconTarget = Join-Path $ProjectRoot 'windows\runner\resources\app_icon.ico'
    if ((Test-Path $IconSource) -and (Test-Path (Split-Path $IconTarget -Parent))) {
        Copy-Item -LiteralPath $IconSource -Destination $IconTarget -Force
    }

    # Set the native window title without regex or quote-sensitive patterns.
    $RunnerMain = Join-Path $ProjectRoot 'windows\runner\main.cpp'
    if (Test-Path $RunnerMain) {
        $runnerText = [System.IO.File]::ReadAllText($RunnerMain)
        $titleMarker = 'CreateAndShow(L"'
        $markerIndex = $runnerText.IndexOf($titleMarker, [System.StringComparison]::Ordinal)

        if ($markerIndex -ge 0) {
            $titleStart = $markerIndex + $titleMarker.Length
            $titleEnd = $runnerText.IndexOf('"', $titleStart)
            if ($titleEnd -gt $titleStart) {
                $runnerText = $runnerText.Substring(0, $titleStart) + 'TDP Racing Next' + $runnerText.Substring($titleEnd)
                Set-Content -LiteralPath $RunnerMain -Value $runnerText -Encoding UTF8
            }
        }
    }

    # Start from clean Flutter outputs so stale generated code from an older
    # package cannot leak into the current build. This does not delete user data.
    Invoke-Checked -Command 'flutter' -Arguments @('clean') | Out-Null
    Invoke-Checked -Command 'flutter' -Arguments @('pub', 'get') | Out-Null
    Invoke-Checked -Command $DartExe -Arguments @('run', 'build_runner', 'build', '--delete-conflicting-outputs') | Out-Null
    Invoke-Checked -Command $DartExe -Arguments @('format', 'lib', 'test') | Out-Null

    if (-not $SkipAnalyze) {
        # Keep analyzer output visible, but don't fail the build for info-level
        # style/deprecation suggestions. Warnings and errors remain fatal.
        Invoke-Checked -Command 'flutter' -Arguments @('analyze', '--no-fatal-infos') | Out-Null
    }

    if (-not $SkipTests) {
        if (Test-Path -LiteralPath $TestLog) {
            Remove-Item -LiteralPath $TestLog -Force
        }
        Write-Host "`n> flutter test --reporter expanded" -ForegroundColor Cyan
        # Do not pipe this command through Out-Null: the expanded test report is
        # essential for diagnosing widget/domain test failures on the user's PC.
        & flutter test --reporter expanded 2>&1 | Tee-Object -FilePath $TestLog
        $testExitCode = $LASTEXITCODE
        if ($null -eq $testExitCode) { $testExitCode = 0 }
        if ($testExitCode -ne 0) {
            throw "Flutter tests failed with exit code $testExitCode. Full report: $TestLog"
        }
    }

    Invoke-Checked -Command 'flutter' -Arguments @('build', 'windows', '--release') | Out-Null

    $RunnerRelease = Join-Path $ProjectRoot 'build\windows\x64\runner\Release'
    if (-not (Test-Path $RunnerRelease)) {
        throw "Release folder was not found: $RunnerRelease"
    }

    if (Test-Path $ReleaseRoot) {
        Remove-Item -LiteralPath $ReleaseRoot -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $ReleaseRoot | Out-Null
    Copy-Item -Path (Join-Path $RunnerRelease '*') -Destination $ReleaseRoot -Recurse -Force

    $BuiltExe = Get-ChildItem -Path $ReleaseRoot -Filter '*.exe' -File | Select-Object -First 1
    if ($null -eq $BuiltExe) {
        throw 'Flutter build completed but no EXE was found in the Release folder.'
    }

    $FriendlyExe = Join-Path $ReleaseRoot 'TDP-Racing-Next.exe'
    if ($BuiltExe.FullName -ne $FriendlyExe) {
        Move-Item -LiteralPath $BuiltExe.FullName -Destination $FriendlyExe -Force
    }

    $readmeLines = @(
        'TDP RACING NEXT 2.2.10 - WINDOWS x64',
        '',
        'RUN',
        '1. Extract the full ZIP to a folder.',
        '2. Run TDP-Racing-Next.exe.',
        '3. Keep the EXE in this folder; it uses flutter_windows.dll, data and local plugins.',
        '',
        'DATA',
        'The SQLite database is stored in the current Windows user profile.',
        'Driver photos are stored in the application support folder.',
        'Create a JSON backup in Settings before reinstalling or moving the user profile.',
        '',
        'REQUIREMENTS',
        'Flutter SDK and Visual Studio C++ are required to BUILD, not to RUN the packaged app.',
        'The release folder contains the Flutter engine and native plugins required at runtime.'
    )
    Set-Content -LiteralPath (Join-Path $ReleaseRoot 'LEIA-ME.txt') -Value $readmeLines -Encoding UTF8

    $ZipPath = Join-Path $DistRoot "$ReleaseName.zip"
    if (Test-Path $ZipPath) {
        Remove-Item -LiteralPath $ZipPath -Force
    }
    Compress-Archive -Path (Join-Path $ReleaseRoot '*') -DestinationPath $ZipPath -CompressionLevel Optimal

    Write-Host "`nBUILD COMPLETED" -ForegroundColor Green
    Write-Host "Executable: $FriendlyExe"
    Write-Host "Package:    $ZipPath"
}
catch {
    Write-Host "`nBUILD FAILED: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "See log: $LogFile" -ForegroundColor Yellow
    exit 1
}
finally {
    Stop-Transcript | Out-Null
}

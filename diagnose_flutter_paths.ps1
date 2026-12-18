$ErrorActionPreference = 'Continue'
Write-Host '=== TDP Racing - Flutter/Dart path diagnostic ===' -ForegroundColor Cyan
Write-Host "FLUTTER_ROOT env: $env:FLUTTER_ROOT"
Write-Host "PATH flutter entries:"
where.exe flutter
Write-Host "PATH dart entries:"
where.exe dart
$cmd = Get-Command flutter -ErrorAction SilentlyContinue
if ($cmd -and $cmd.Source) {
    $bin = Split-Path -Parent $cmd.Source
    $root = Split-Path -Parent $bin
    $dartExe = Join-Path $root 'bin\cache\dart-sdk\bin\dart.exe'
    Write-Host "Resolved Flutter: $($cmd.Source)"
    Write-Host "Bundled Dart: $dartExe"
    if (Test-Path -LiteralPath $dartExe) { & $dartExe --version } else { Write-Host 'Bundled dart.exe not found' -ForegroundColor Red }
}
Write-Host '=== End diagnostic ===' -ForegroundColor Cyan

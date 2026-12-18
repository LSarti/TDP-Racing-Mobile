$ErrorActionPreference = 'Stop'
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw 'Flutter não foi encontrado no PATH. Instale o Flutter SDK e reinicie o terminal.'
}

Write-Host '== Verificando Android SDK / Flutter ==' -ForegroundColor Cyan
flutter doctor -v

if (-not (Test-Path (Join-Path $ProjectRoot 'android'))) {
  Write-Host '== Gerando a plataforma Android ==' -ForegroundColor Cyan
  flutter create --platforms=android --org com.tdpracing --project-name tdp_racing_next .
  if ($LASTEXITCODE -ne 0) { throw 'Não foi possível gerar os arquivos Android.' }
}

Write-Host '== Configurando internet e ícone ==' -ForegroundColor Cyan
python scripts/prepare_android.py
if ($LASTEXITCODE -ne 0) { throw 'Falha na preparação do projeto Android.' }

Write-Host '== Baixando dependências ==' -ForegroundColor Cyan
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get falhou.' }

dart run build_runner build --delete-conflicting-outputs
if ($LASTEXITCODE -ne 0) { throw 'A geração do Drift falhou.' }

dart format lib test
if ($LASTEXITCODE -ne 0) { throw 'A formatação do Dart falhou.' }

flutter analyze --no-fatal-infos
if ($LASTEXITCODE -ne 0) { throw 'flutter analyze encontrou erros.' }

flutter test
if ($LASTEXITCODE -ne 0) { throw 'Os testes Flutter falharam.' }

Write-Host '== Compilando APK Release ==' -ForegroundColor Cyan
flutter build apk --release
if ($LASTEXITCODE -ne 0) { throw 'A compilação do APK falhou.' }

$Apk = Join-Path $ProjectRoot 'build\app\outputs\flutter-apk\app-release.apk'
if (-not (Test-Path $Apk)) { throw 'O APK não foi encontrado após a compilação.' }
Write-Host "APK criado: $Apk" -ForegroundColor Green

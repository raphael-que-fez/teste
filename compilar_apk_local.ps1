$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot\mobile_app"

Write-Host "=== Compilador do APK Nativo (GPS Tracker) ===" -ForegroundColor Cyan

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "[AVISO] O Flutter SDK / Android SDK nao foi encontrado nesta maquina." -ForegroundColor Yellow
    Write-Host "Voce tem 2 opcoes para gerar o arquivo instalavel (.apk):"
    Write-Host "  1) SEM INSTALAR NADA NO PC (Recomendado): Suba esta pasta para um repositorio"
    Write-Host "     privado no GitHub. O arquivo .github/workflows/build-apk.yml compila o APK"
    Write-Host "     automaticamente na nuvem em ~3 minutos (aba Actions -> GPSTracker-Android-APK)."
    Write-Host "  2) COMPILAR LOCALMENTE: Instale o Flutter + Android Studio e rode este script novamente."
    exit 1
}

$manifestBackup = Get-Content "android\app\src\main\AndroidManifest.xml" -Raw -Encoding UTF8

Write-Host "[1/4] Gerando arquivos base Gradle do Android..."
flutter create . --platforms=android --org com.utilitarios --project-name gps_tracker_app

Write-Host "[2/4] Restaurando permissoes de GPS em 2o plano no AndroidManifest.xml..."
Set-Content -Path "android\app\src\main\AndroidManifest.xml" -Value $manifestBackup -Encoding UTF8

$ktsFile = "android\app\build.gradle.kts"
$groovyFile = "android\app\build.gradle"

if (Test-Path $ktsFile) {
    $content = Get-Content $ktsFile -Raw
    $content = $content -replace "minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 24"
    if ($content -notmatch "isCoreLibraryDesugaringEnabled") {
        $content = $content -replace "compileOptions\s*\{", "compileOptions {`n        isCoreLibraryDesugaringEnabled = true"
        $content = $content + "`ndependencies {`n    coreLibraryDesugaring(`"com.android.tools:desugar_jdk_libs:2.1.4`")`n}`n"
    }
    Set-Content -Path $ktsFile -Value $content -Encoding UTF8
} elseif (Test-Path $groovyFile) {
    $content = Get-Content $groovyFile -Raw
    $content = $content -replace "minSdk\s+flutter\.minSdkVersion", "minSdk 24"
    $content = $content -replace "minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 24"
    if ($content -notmatch "coreLibraryDesugaringEnabled") {
        $content = $content -replace "compileOptions\s*\{", "compileOptions {`n        coreLibraryDesugaringEnabled true"
        $content = $content + "`ndependencies {`n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'`n}`n"
    }
    Set-Content -Path $groovyFile -Value $content -Encoding UTF8
}

Write-Host "[3/4] Baixando pacotes e compilando APK Release..."
flutter pub get
flutter build apk --release

$apkOut = Resolve-Path "build\app\outputs\flutter-apk\app-release.apk"
Copy-Item $apkOut "$PSScriptRoot\GPSTracker.apk" -Force
Write-Host ""
Write-Host "[4/4] APK gerado com sucesso em: $PSScriptRoot\GPSTracker.apk" -ForegroundColor Green

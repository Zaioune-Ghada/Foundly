# Rebuilds the Flutter web app and publishes it to Firebase Hosting.
#
#   .\tool\deploy_web.ps1
#
# The app is served from https://foundly-mobile.web.app
# The /apk link is a redirect configured in firebase.json, so the APK is
# NOT uploaded here and does not need to be rebuilt when only the UI changes.

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$key = Join-Path $root "firebase-admin-setup\serviceAccountKey.json.json"
if (Test-Path $key) {
  $env:GOOGLE_APPLICATION_CREDENTIALS = $key
  Write-Host "Using service account credentials." -ForegroundColor Cyan
} else {
  Write-Host "No service account key found; relying on 'firebase login'." -ForegroundColor Yellow
}

Write-Host "Building web release..." -ForegroundColor Cyan
flutter build web --release

# 'flutter build web' clears build/web, so re-add the static install page.
New-Item -ItemType Directory -Force build\web\download | Out-Null
Copy-Item web\download\index.html build\web\download\index.html -Force

Write-Host "Deploying to Firebase Hosting..." -ForegroundColor Cyan
firebase deploy --only hosting --project foundly-mobile

Write-Host ""
Write-Host "Live: https://foundly-mobile.web.app" -ForegroundColor Green
Write-Host "APK : https://foundly-mobile.web.app/apk" -ForegroundColor Green

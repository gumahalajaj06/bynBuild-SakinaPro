@echo off
cd /d "%~dp0"
call flutter build apk --release --target-platform android-arm64
echo.
echo APK: build\app\outputs\flutter-apk\app-release.apk

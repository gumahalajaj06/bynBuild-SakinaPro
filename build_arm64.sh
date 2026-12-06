#!/usr/bin/env bash
# Builds a release APK for 64-bit ARM (arm64-v8a) devices.
set -e
cd "$(dirname "$0")"
flutter build apk --release --target-platform android-arm64
echo ""
echo "APK: build/app/outputs/flutter-apk/app-release.apk"

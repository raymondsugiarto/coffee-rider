#!/bin/bash
# Build development APK

echo "Building Development APK..."
cp .env.example .env
flutter build apk --release
echo "Development APK built successfully!"
echo "Location: build/app/outputs/flutter-apk/app-release.apk"

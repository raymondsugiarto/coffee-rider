#!/bin/bash
# Build production APK

echo "Building Production APK..."

# Check if .env.production exists
if [ ! -f .env.production ]; then
    echo "Error: .env.production file not found!"
    echo "Please create .env.production with your production settings."
    exit 1
fi

# Backup current .env if exists
if [ -f .env ]; then
    cp .env .env.backup
fi

# Use production environment
cp .env.production .env
flutter build apk --release

# Restore development environment
if [ -f .env.backup ]; then
    mv .env.backup .env
else
    cp .env.example .env
fi

echo "Production APK built successfully!"
echo "Location: build/app/outputs/flutter-apk/app-release.apk"

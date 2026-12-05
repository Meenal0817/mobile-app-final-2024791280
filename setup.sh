#!/usr/bin/env bash
# One-time setup (macOS / Linux). Run from this folder:  bash setup.sh
# 1) generates the android/ and ios/ folders
# 2) adds the INTERNET permission and the launcher label
set -e

# flutter create must not overwrite our own files, so keep a copy and restore it.
BACKUP=$(mktemp -d)
cp -R lib test pubspec.yaml analysis_options.yaml "$BACKUP"/

flutter create --project-name recipe_explorer --platforms=android,ios .

rm -rf lib test
cp -R "$BACKUP"/lib "$BACKUP"/test .
cp "$BACKUP"/pubspec.yaml "$BACKUP"/analysis_options.yaml .

MANIFEST=android/app/src/main/AndroidManifest.xml
if ! grep -q "android.permission.INTERNET" "$MANIFEST"; then
  perl -0pi -e 's|<application|<uses-permission android:name="android.permission.INTERNET"/>\n    <application|' "$MANIFEST"
fi
# Launcher label = your app name (keep in sync with lib/config.dart)
perl -pi -e 's|android:label="[^"]*"|android:label="Kitchen Compass"|' "$MANIFEST"

flutter pub get
echo "Done. Open this folder in Android Studio, start an emulator and press Run."

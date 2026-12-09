#!/bin/bash
# Renames the Dart package (pubspec `name:` and every `package:` import).
# Usage: ./rename_package.sh my_app
# The Android applicationId / iOS bundle id are separate: change them in
# android/app/build.gradle.kts and the Xcode project.
set -e
NEW=$1
OLD=$(grep -m1 '^name:' pubspec.yaml | awk '{print $2}')
if [ -z "$NEW" ] || ! [[ $NEW =~ ^[a-z][a-z0-9_]*$ ]]; then
  echo "❌ Usage: ./rename_package.sh <snake_case_name>"
  exit 1
fi
sed -i.bak "s/^name: $OLD$/name: $NEW/" pubspec.yaml && rm pubspec.yaml.bak
grep -rl "package:$OLD/" lib test | while read -r f; do
  sed -i.bak "s#package:$OLD/#package:$NEW/#g" "$f" && rm "$f.bak"
done
flutter pub get
dart run build_runner build --delete-conflicting-outputs
echo "✅ Renamed $OLD → $NEW"

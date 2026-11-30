#!/usr/bin/env bash
# Generates any missing Flutter platform folders with `flutter create`.
#
# `flutter create` only adds files that don't exist yet, so the hand-written
# Dart sources, tests, pubspec and analysis options in this repo are never
# touched. Generated folders are then customised (display name, permissions)
# by tool/customize_platforms.sh.
set -euo pipefail

cd "$(dirname "$0")/.."

missing=()
for dir in android ios linux macos windows web; do
  [ -d "$dir" ] || missing+=("$dir")
done

if [ ${#missing[@]} -eq 0 ]; then
  echo "All platform folders are present."
  exit 0
fi

platforms="$(IFS=,; echo "${missing[*]}")"
echo "Generating platform folders: $platforms"
flutter create --platforms="$platforms" --org com.duka --project-name duka --no-pub .

tool/customize_platforms.sh

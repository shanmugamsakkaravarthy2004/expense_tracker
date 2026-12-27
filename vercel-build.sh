#!/usr/bin/env bash
set -euo pipefail

# Vercel's build image does not include the Flutter SDK. Install the stable
# SDK for this build, then emit the static web app into Vercel's output folder.
FLUTTER_DIR="${TMPDIR:-/tmp}/flutter-sdk"
if [[ ! -x "$FLUTTER_DIR/bin/flutter" ]]; then
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
flutter config --enable-web
# Allow Pub to resolve the SDK's compatible transitive packages. The Flutter
# stable SDK on Vercel may be newer than the one that generated pubspec.lock.
flutter pub get
flutter build web --release

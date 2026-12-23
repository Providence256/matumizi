#!/usr/bin/env bash
# Builds Matumizi for a store, obfuscated, and sends its symbols to
# Crashlytics so its crash reports stay readable.
#
#   tool/build_release.sh android   # app bundle for Google Play
#   tool/build_release.sh ios       # .ipa for the App Store
#   tool/build_release.sh android --no-upload   # build only
#
# The symbols are kept in symbols/<version>/<platform>/ (not in git): keep
# that folder for as long as the version is in use, it is the only way to
# read its stack traces again. See README, "Release builds".
set -euo pipefail

cd "$(dirname "$0")/.."

platform="${1:-}"
upload=true
[ "${2:-}" = "--no-upload" ] && upload=false

case "$platform" in
  android)
    target=appbundle
    app_id="1:567896834896:android:0084b78e6d1c8d475ae255"
    ;;
  ios)
    target=ipa
    app_id="1:567896834896:ios:32c17f26598e7c565ae255"
    ;;
  *)
    echo "Usage: $0 android|ios [--no-upload]" >&2
    exit 64
    ;;
esac

version="$(grep -m1 '^version:' pubspec.yaml | awk '{print $2}')"
symbols="symbols/$version/$platform"

# A store never takes the same build number twice: symbols already here
# belong to a build that may have shipped, and must not be replaced.
if [ -e "$symbols" ]; then
  echo "$symbols already exists: run 'dart run tool/bump_version.dart build'" >&2
  echo "first (or delete that folder if its build was never sent)." >&2
  exit 1
fi

flutter build "$target" --release \
  --obfuscate --split-debug-info="$symbols"

if ! $upload; then
  echo "Built. Symbols in $symbols, not sent (--no-upload)."
  exit 0
fi

# Dart stack traces (both platforms).
firebase crashlytics:symbols:upload --app="$app_id" "$symbols"

# iOS native crashes: the dSYM files of the archive. (On Android, the
# Crashlytics Gradle plugin already sends the R8 mapping file.)
if [ "$platform" = ios ]; then
  tool=build/ios/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/upload-symbols
  dsyms=build/ios/archive/Runner.xcarchive/dSYMs
  "$tool" -gsp ios/Runner/GoogleService-Info.plist -p ios "$dsyms"
fi

echo "Built and symbols sent. Keep $symbols."

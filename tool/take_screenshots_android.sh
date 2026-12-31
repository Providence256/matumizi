#!/usr/bin/env bash
# Takes the Google Play screenshots with Maestro, in demo mode, on two
# emulators the script creates and deletes: a phone and a 10" tablet.
#
#   tool/take_screenshots_android.sh [light|dark] [languages...]
#   tool/take_screenshots_android.sh light en fr      (the default)
#
# Pictures: screenshots/android/<light|dark>/<language>/<device>/<n>_<screen>.png
# Needs Maestro (~/.maestro/bin/maestro or on the PATH) and the system
# image below in the Android SDK.
set -euo pipefail
cd "$(dirname "$0")/.."

APPEARANCE="${1:-light}"
[ $# -gt 0 ] && shift
if [ $# -gt 0 ]; then LANGS=("$@"); else LANGS=(en fr); fi
MAESTRO="$(command -v maestro || echo "$HOME/.maestro/bin/maestro")"
export MAESTRO_CLI_NO_ANALYTICS=1
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
AVDMANAGER="$SDK/cmdline-tools/latest/bin/avdmanager"
EMULATOR="$SDK/emulator/emulator"
ADB="$SDK/platform-tools/adb"
IMAGE="system-images;android-35;google_apis;arm64-v8a"
# A port of its own, away from the usual 5554 (adb only follows
# emulators on ports 5555 to 5586).
PORT=5580
SERIAL="emulator-$PORT"
DEVICES=("phone|pixel_9" "tablet_10|pixel_tablet")
[ "$APPEARANCE" = dark ] && NIGHT=yes || NIGHT=no

# A clean status bar: 9:41, full battery and Wi-Fi (no "!"), no mobile
# signal, no notifications. Sent again before each run, in case SystemUI
# lost part of it.
clean_status_bar() {
  local cmd action
  for cmd in "enter" "clock -e hhmm 0941" "battery -e level 100 -e plugged false" \
    "network -e wifi show -e level 4 -e fully true" "network -e mobile hide" \
    "notifications -e visible false"; do
    set -- $cmd
    action="$1"; shift
    "$ADB" -s "$SERIAL" shell am broadcast -a com.android.systemui.demo \
      -e command "$action" "$@" >/dev/null
  done
  sleep 2
}

AVD=""
cleanup() {
  "$ADB" -s "$SERIAL" emu kill >/dev/null 2>&1 || true
  sleep 3
  [ -n "$AVD" ] && "$AVDMANAGER" delete avd -n "$AVD" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "Building the demo app…"
flutter build apk --debug --dart-define=DEMO=true
APK="build/app/outputs/flutter-apk/app-debug.apk"

for entry in "${DEVICES[@]}"; do
  name="${entry%%|*}"
  device="${entry##*|}"
  AVD="matumizi_screenshots_$name"
  echo no | "$AVDMANAGER" create avd -n "$AVD" -k "$IMAGE" -d "$device" --force >/dev/null
  "$EMULATOR" -avd "$AVD" -port "$PORT" -no-window -no-audio -no-snapshot \
    -no-boot-anim >/dev/null 2>&1 &
  "$ADB" -s "$SERIAL" wait-for-device
  until [ "$("$ADB" -s "$SERIAL" shell getprop sys.boot_completed | tr -d '\r')" = 1 ]; do
    sleep 2
  done
  # SystemUI drops demo commands sent too early, and the real network
  # icons that come up later sit beside the demo ones: wait for the
  # network to be up and settled first.
  until "$ADB" -s "$SERIAL" shell dumpsys connectivity | grep -q IS_VALIDATED; do
    sleep 2
  done
  sleep 15

  "$ADB" -s "$SERIAL" install -r "$APK" >/dev/null
  "$ADB" -s "$SERIAL" shell cmd uimode night "$NIGHT"
  "$ADB" -s "$SERIAL" shell settings put global sysui_demo_allowed 1

  for lang in "${LANGS[@]}"; do
    # The app follows the language Android gives it (until chosen in the
    # settings, which demo mode forgets at each launch).
    "$ADB" -s "$SERIAL" shell cmd locale set-app-locales app.matumizi --locales "$lang"
    clean_status_bar
    out="$PWD/screenshots/android/$APPEARANCE/$lang/$name"
    mkdir -p "$out"
    echo "→ $name, $lang, $APPEARANCE"
    # Maestro writes the pictures into its run folder only.
    run="$(mktemp -d)"
    "$MAESTRO" --device "$SERIAL" test --test-output-dir "$run" \
      .maestro/store_screenshots.yaml
    find "$run" -name '*.png' -path '*takeScreenshot*' -exec mv {} "$out/" \;
    rm -rf "$run"
  done

  "$ADB" -s "$SERIAL" emu kill >/dev/null 2>&1 || true
  sleep 5
  "$AVDMANAGER" delete avd -n "$AVD" >/dev/null
  AVD=""
done
echo "Done: screenshots/android/"

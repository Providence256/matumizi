#!/usr/bin/env bash
# Takes the App Store screenshots with Maestro, in demo mode, on two
# simulators the script creates and deletes: iPhone 6.9" and iPad 13".
#
#   tool/take_screenshots_ios.sh [light|dark] [languages...]
#   tool/take_screenshots_ios.sh light en fr      (the default)
#   IOS_RUNTIME=com.apple.CoreSimulator.SimRuntime.iOS-26-4 tool/take_screenshots_ios.sh
#
# Pictures: screenshots/ios/<light|dark>/<language>/<device>/<n>_<screen>.png
# Needs Maestro (~/.maestro/bin/maestro or on the PATH).
set -euo pipefail
cd "$(dirname "$0")/.."

APPEARANCE="${1:-light}"
[ $# -gt 0 ] && shift
if [ $# -gt 0 ]; then LANGS=("$@"); else LANGS=(en fr); fi
MAESTRO="$(command -v maestro || echo "$HOME/.maestro/bin/maestro")"
export MAESTRO_CLI_NO_ANALYTICS=1
# IOS_RUNTIME=com.apple.CoreSimulator.SimRuntime.iOS-26-4 to pick one;
# the newest by default.
RUNTIME="${IOS_RUNTIME:-}"
[ -n "$RUNTIME" ] || RUNTIME="$(xcrun simctl list runtimes -j | python3 -c \
  'import json,sys; r=[x for x in json.load(sys.stdin)["runtimes"] if x["platform"]=="iOS" and x["isAvailable"]]; print(r[-1]["identifier"])')"
DEVICES=(
  "iphone_6.9|com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro-Max"
  "ipad_13|com.apple.CoreSimulator.SimDeviceType.iPad-Pro-13-inch-M5-12GB"
)

CREATED=()
cleanup() {
  # (Bash 3 calls an empty array unbound.)
  for udid in ${CREATED[@]+"${CREATED[@]}"}; do
    xcrun simctl shutdown "$udid" 2>/dev/null || true
    xcrun simctl delete "$udid" 2>/dev/null || true
  done
}
trap cleanup EXIT

echo "Building the demo app for the simulator…"
flutter build ios --simulator --debug --dart-define=DEMO=true
APP="build/ios/iphonesimulator/Runner.app"

for entry in "${DEVICES[@]}"; do
  name="${entry%%|*}"
  type="${entry##*|}"
  udid="$(xcrun simctl create "Matumizi screenshots $name" "$type" "$RUNTIME")"
  CREATED+=("$udid")
  xcrun simctl boot "$udid"
  xcrun simctl bootstatus "$udid" >/dev/null
  # A new simulator shows its own notifications at first boot ("Ready for
  # Apple Intelligence"…), over the app: let them come and go first.
  sleep 60
  xcrun simctl ui "$udid" appearance "$APPEARANCE"
  xcrun simctl status_bar "$udid" override --time 9:41 \
    --dataNetwork wifi --wifiBars 3 --cellularBars 4 \
    --batteryState charged --batteryLevel 100
  # A freshly booted simulator sometimes refuses the first install.
  for try in 1 2 3 4 5; do
    xcrun simctl install "$udid" "$APP" && break
    [ "$try" = 5 ] && exit 1
    sleep 5
  done

  for lang in "${LANGS[@]}"; do
    # The app follows the phone's language (until chosen in the settings,
    # which demo mode forgets at each launch).
    xcrun simctl spawn "$udid" defaults write -g AppleLanguages -array "$lang"
    case "$lang" in
      en) locale=en_US ;;
      fr) locale=fr_FR ;;
      *) locale="$lang" ;;
    esac
    xcrun simctl spawn "$udid" defaults write -g AppleLocale "$locale"
    # The status bar (the iPad shows the date) only reads the region at
    # boot: restart, then clean the status bar again.
    xcrun simctl shutdown "$udid"
    xcrun simctl boot "$udid"
    xcrun simctl bootstatus "$udid" >/dev/null
    xcrun simctl ui "$udid" appearance "$APPEARANCE"
    xcrun simctl status_bar "$udid" override --time 9:41 \
      --dataNetwork wifi --wifiBars 3 --cellularBars 4 \
      --batteryState charged --batteryLevel 100
    out="$PWD/screenshots/ios/$APPEARANCE/$lang/$name"
    mkdir -p "$out"
    echo "→ $name, $lang, $APPEARANCE"
    # Maestro writes the pictures into its run folder only.
    run="$(mktemp -d)"
    "$MAESTRO" --device "$udid" test --test-output-dir "$run" \
      .maestro/store_screenshots.yaml
    find "$run" -name '*.png' -path '*takeScreenshot*' -exec mv {} "$out/" \;
    rm -rf "$run"
  done
done
echo "Done: screenshots/ios/"

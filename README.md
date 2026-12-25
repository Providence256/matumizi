# Matumizi

Matumizi is an expense and budget tracker for Android and iOS, in French and
English. It works offline first: data is stored on the phone (Hive) and synced
to Firestore when the user is signed in.

What the app does:

- accounts, transactions (with receipt photos), transfers between accounts;
- categories, monthly budgets with alerts, savings goals, debts;
- recurring transactions, subscriptions, reminders and notifications;
- overview charts by period, CSV export, a home-screen widget;
- several currencies with exchange rates;
- PIN or biometric lock, light and dark themes.

## Architecture

The code follows Andrea Bizzotto's feature-first architecture with Riverpod
("Flutter App Architecture with Riverpod").

```
lib/
  main.dart                     # only starts AppBootstrap
  src/
    app.dart                    # MaterialApp.router, light/dark theme, l10n
    app_bootstrap.dart          # start-up (Hive, time zones, notifications)
    app_bootstrap_firebase.dart # production variant (Firebase)
    common_widgets/             # widgets shared by several features
    constants/                  # keys, asset paths
    exceptions/                 # AppException, ErrorLogger
    localization/               # .arb files and generated l10n code
    routing/                    # go_router, AppRoute, redirects, tab shell
    theme/                      # ThemeData and ThemeExtensions (see theme/README.md)
    utils/                      # formatting, Hive, Dio, AsyncValue extensions
    features/<feature>/
      presentation/             # screens, widgets, controllers (Notifier, AsyncNotifier)
      application/              # services that coordinate several repositories
      domain/                   # immutable models and pure logic
      data/                     # repositories (interface + Hive/Firestore/fake)
```

Dependencies go one way: presentation → application → data → domain.

Rules the code follows:

- Widgets only display. They watch providers and call controller methods.
  Every write goes through a controller.
- Errors reach the screen through `ref.listen(…, (_, s) => s.showToastOnError(context))`.
- No legacy Riverpod API (`StateNotifier`, `StateProvider`). Providers are
  written with `@riverpod` (riverpod_generator).
- Logs go through `dart:developer` `log()` via `ErrorLogger`, never `print`.
- Widgets read every colour, text style, radius and spacing from the theme
  (`context.palette`, `context.textStyles`…). See
  [lib/src/theme/README.md](lib/src/theme/README.md).
- Keep widgets small. Every file in `lib/src/features` stays under 300 lines.

## Getting started

Requirements: Flutter 3.47 (stable) or later, Xcode for iOS, Android Studio or
the Android SDK for Android.

```sh
flutter pub get
flutter run
```

### App Check in development

Firebase App Check refuses requests that don't come from the store app. On
emulators and simulators, debug builds send a debug token instead. Put it in
`dart_defines.local.json` (git-ignored, never commit it: it lets anyone pass
App Check):

```json
{ "APP_CHECK_DEBUG_TOKEN": "<a UUID registered in the Firebase console>" }
```

and run with `flutter run --dart-define-from-file=dart_defines.local.json`.
Register the token in the Firebase console: App Check > Apps > (each app) >
Manage debug tokens. Without the file, the SDK makes a token per install and
prints it in the logs on first launch.

The Firebase configuration (`lib/firebase_options.dart`,
`android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`) is in
the repository. To point the app at another Firebase project, run
`flutterfire configure`.

## Commands

| What | Command |
| --- | --- |
| Translations: regenerate after editing `lib/src/localization/app_*.arb` | `flutter gen-l10n` |
| Riverpod providers: regenerate `*.g.dart` after editing a `@riverpod` | `dart run build_runner build -d` |
| Static analysis (must report no issues) | `flutter analyze` |
| Formatting | `dart format lib test test_regression integration_test` |
| Tests | `flutter test` |
| Golden captures: 12 main screens, light and dark, French and English, compared on Linux only (the CI); skipped on a Mac. After a visual change, run the **CI** workflow by hand on the branch with **Update goldens** ticked (Actions tab): it commits the new captures, then run CI again | `test/goldens/` |
| Screen regression check (light and dark captures of every screen) | `flutter test test_regression` |
| Integration tests: the 6 main journeys on a simulator or phone (about 3 min) | `flutter test integration_test -d <device>` |
| Logo: redraw the brand images after editing `tool/render_brand.py` (needs Chrome) | `python3 tool/render_brand.py` |
| App icons (Android, iOS) from `assets/brand` | `dart run flutter_launcher_icons` |
| Launch screen (light and dark) from `assets/brand` | `dart run flutter_native_splash:create` |
| Version: bump before a store upload (see Release) | `dart run tool/bump_version.dart build` |
| Website: landing page, privacy policy and terms (`website/`, Jekyll; needs `brew install ruby`) plus the pages of `hosting/` (sign-in email links, account deletion) | `firebase deploy --only hosting` (builds first with `website/build.sh`) |
| Website: preview locally, with the real security headers | `bash website/build.sh serve`, then http://localhost:4000 |
| Firestore rules | `firebase deploy --only firestore:rules` |
| Firestore rules tests (also run by the CI, job `rules`) | `cd firestore-tests && npm install && npm test` (needs Java 21) |
| Storage rules (receipt photos) | `firebase deploy --only storage` |
| Storage rules check, in the local emulator (needs Java 21; also run by the CI) | `firebase emulators:exec --only storage --project demo-matumizi "bash tool/check_storage_rules.sh"` |

Continuous integration (`.github/workflows/ci.yml`) runs on every push and
pull request: generated code up to date, formatting, analysis, no `print()`
in `lib/`, tests and an Android debug build. The unsigned iOS release build
runs only on `main` or when started by hand from the Actions tab, on an
Intel Mac (`macos-15-intel`), and does not turn the run red if it fails or
gets no Mac: check its result by hand.

Receipt photos are synced through Cloud Storage for Firebase, under
`users/<uid>/attachments/<id>.jpg` (`AttachmentSync`). The project must be
on the Blaze plan, with the default bucket created in the console.

`build_runner` only generates the Riverpod providers (see `build.yaml`). The
four Hive adapters in `domain/` are kept by hand: do not regenerate them.

The screen regression check compares each screen with reference captures. `GOLDENS_TEXT_SCALE=2` takes the captures with the phone's text size at 200 % (`GOLDENS_DEVICE=ipad`: at iPad size); use another `GOLDENS_DIR` for them.
Write the references first with `--update-goldens`. `GOLDENS_DIR` sets where
the references go. The screens show today's date, so make the references and
run the check on the same day.

## Release

The app identifier is `app.matumizi` (Android and iOS). It can never change
once the app is published. The full checklist is in `plan.md` (phases 2 and 9).

**Android signing.** Release builds are signed with the upload key, read from
`android/key.properties` (not in git):

```properties
storeFile=/absolute/path/to/matumizi-upload.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

Without this file, release builds stop with an error (they are never signed
with the debug key). Google Play re-signs the app with its own key (Play App
Signing). If the upload key is lost, it can be reset from the Play Console.
Keep a copy of the `.jks` file and its password in a password manager.

Release builds are shrunk by R8 (`isMinifyEnabled`, `isShrinkResources`).
Rules: `android/app/proguard-rules.pro`; resources only used by name are kept
by `android/app/src/main/res/raw/keep.xml`.

#### Release builds

Store builds are obfuscated (`--obfuscate`): the Dart names are scrambled,
and the files needed to read stack traces again (`--split-debug-info`) are
sent to Crashlytics. One script does both:

```sh
tool/build_release.sh android   # app bundle for Google Play
tool/build_release.sh ios       # .ipa for the App Store
```

The symbols are kept in `symbols/<version>/<platform>/`, outside git. Keep
that folder (in a backup, with the upload key) for as long as the version is
in use: without it, its crash reports cannot be read. The script refuses a
version whose symbols already exist: bump the build number first. On iOS it
also sends the dSYM files (native crashes); on Android, the Crashlytics Gradle
plugin sends the R8 mapping file by itself. `--no-upload` builds without
sending anything. In an obfuscated build, the error types in reports
(`RedactedError.type`) are scrambled too; the stack trace is what to read.

#### Start-up time

Target: the first screen in under 2 s on a mid-range Android phone. Measured
on a real phone in profile mode (an emulator or the debug mode says nothing):

```sh
flutter run --profile --trace-startup -d <phone>
```

`build/start_up_info.json` then gives `timeToFirstFrameMicros`. Each step
before the first frame (Firebase, Hive, App Check…) also writes its duration
to the log under `Startup` (`lib/src/utils/startup_timer.dart`). What can wait
(home screen widget, reminders, recurring transactions) already starts after
`runApp`, in `AppBootstrap.startServices`.

### Full export and restore (JSON)

Settings > Account > "Export my data" writes all the user's data to
`matumizi_<date>.json` and opens the share sheet. The records are the ones
the cloud sync stores (same codecs, `lib/src/features/backup/`, format
described in `BackupFormat`); balances are rebuilt from the transactions and
photos are not included. The list of data kinds, `userCollections`, is shared
by the sync and the export: add a new kind there.

"Restore from an export" (same section) reads such a file back
(`BackupImporter`) and only adds what is missing: a record whose id is already
in the app keeps its current version, so a restore never overwrites or
deletes anything. Files from a newer format version are refused.

### Store reviews

`lib/src/features/review/`: after a positive moment (a new transaction, a
goal just reached), the app may ask the store for a review (`in_app_review`):
not before 7 days of use and 10 transactions, once per version, 120 days
between two requests (`ReviewPolicy`). The stores may still show nothing.
Off in tests and the demo mode. Profile > About has "Rate the app", hidden on
iOS until `AppLinks.appStoreId` is set (the Apple ID of the App Store Connect
record). Testing it for real: on Android only for an app installed from Google
Play (internal testing track); iOS shows the window in development but
never sends the review, and shows nothing on TestFlight.

### Demo mode

`--dart-define=DEMO=true` starts the app with made-up data and nothing real
behind it, for the store captures: no Firebase (a demo user is already
signed in), its own Hive folder emptied at each start, fixed exchange rates,
no notifications. Changing the language in the app rebuilds the data in that
language. Code: `lib/src/app_bootstrap_fakes.dart`, `lib/src/features/demo/`.

```sh
flutter run --dart-define=DEMO=true
```

Never ship a build made with `DEMO=true`.

### Usage statistics (Google Analytics)

A few anonymous events go to Google Analytics for Firebase, through
`AnalyticsService` (`lib/src/features/analytics/`): sign-up, first account,
transactions, budgets, transfers, goals, debts, reminders, export, restore,
app lock, widget, plus the screens and four user properties (language,
theme, default currency, app lock). Events carry kinds only, never amounts,
names, emails or the uid. The advertising ID is not used (`AD_ID`
permission removed on Android, no `IdentitySupport` on iOS).

Users turn it off in Settings > Privacy; the choice stays on the phone.
Nothing is sent in debug builds or in demo mode. To see events live in
Firebase console > Analytics > DebugView, run a debug build with
`--dart-define=ANALYTICS_DEBUG=true` (on Android, also
`adb shell setprop debug.firebase.analytics.app app.matumizi`; on iOS, add
`-FIRDebugEnabled` to the scheme's launch arguments).

Add an event in `analytics_event.dart`, and say what it sends in the
privacy policy (`website/_pages/`) and `docs/fiches_stores.md`.

The same switch covers Firebase Performance Monitoring
(`performance_client.dart`): the `startup` trace (until the first frame,
one `<step>_ms` metric per `timeStartupStep`), the `initial_sync` trace
(until the cloud answers) and the exchange-rate requests (Dio's
`PerformanceInterceptor`). Off in debug builds too; `ANALYTICS_DEBUG`
turns it on. Measures show in Firebase console > Performance after about
12 hours.

### Crash reports (Crashlytics)

Serious errors and crashes go to Firebase Crashlytics, through `ErrorLogger`
(`lib/src/exceptions/`). Collection is off in debug builds. Reports carry the
account's uid, never its email, and email addresses are removed from error
texts before sending. They also say which screen was open (key `screen`)
and which ones came before (logs), as route patterns such as
`/home/transaction/:id`, never the ids (`lib/src/routing/screen_tracker.dart`).

Release builds upload what Crashlytics needs to show readable stack traces:

- Android: R8's mapping file, by the Crashlytics Gradle plugin;
- iOS: the dSYM, by the "Upload Crashlytics Symbols" build phase of Runner
  (Release only).

To check that reports arrive, build with the crash test on (collection is
then on even in debug, so the iOS simulator works), long-press the version
in Profile > About, stop the app and start it again (the report is sent at
the next launch, not after a hot restart), then look in Firebase console >
Crashlytics, with the right app chosen at the top (`app.matumizi`, Android
or iOS). Until a first report arrives, the console only shows "Add SDK".

```sh
flutter run --dart-define=CRASH_TEST=true --dart-define-from-file=dart_defines.local.json
```

Never ship a build made with `CRASH_TEST=true`.

### Version

`version:` in `pubspec.yaml` is `x.y.z+build`. Android (`versionName`,
`versionCode`) and iOS (`CFBundleShortVersionString`, `CFBundleVersion`) read
it from there: never set them by hand. The first release is `1.0.0+1`.

- `x.y.z` is the version users see:
  - `major` (x): a big change, such as a redesign or data that older versions
    can no longer read;
  - `minor` (y): new features;
  - `patch` (z): fixes only.
- `build` is one counter shared by Android and iOS. It goes up by one for
  every build sent to a store, test tracks and TestFlight included, and is
  never reused, even when an upload is rejected.

Before each upload, bump it, then tag the commit that was built:

```sh
dart run tool/bump_version.dart build   # same version, new build: 1.0.0+1 -> 1.0.0+2
dart run tool/bump_version.dart patch   # or minor, or major: 1.0.0+2 -> 1.0.1+3
git tag v1.0.1+3
```

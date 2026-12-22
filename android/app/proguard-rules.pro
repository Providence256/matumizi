# R8 rules for release builds (minify + shrink resources, see build.gradle.kts).
#
# Most libraries ship their own rules, applied automatically:
# - Flutter: the Flutter Gradle plugin adds its rules.
# - Firebase (core, auth, firestore): consumer rules in each Android library.
# - flutter_local_notifications 19+: its Gson dependency brings the rules
#   needed for scheduled notifications (plugin README, "ProGuard rules").
# - local_auth: no reflection; it only needs MainActivity to be a
#   FragmentActivity.
#
# Resources only referenced by name (the notification icon) are kept by
# res/raw/keep.xml, not here.

# Flutter's deferred components reference Play Core, which this app does not
# use: without this, R8 stops on the missing classes.
-dontwarn com.google.android.play.core.**

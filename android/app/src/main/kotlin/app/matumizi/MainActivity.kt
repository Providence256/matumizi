package app.matumizi

import android.app.UiModeManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// A FragmentActivity: the fingerprint / face unlock dialog needs one.
class MainActivity : FlutterFragmentActivity() {
    /**
     * Link of the home screen widget button that launched the app, kept for
     * Dart: with a FragmentActivity the home_widget plugin doesn't see the
     * launch intent. Read once, then cleared.
     */
    private var launchLink: String? = null

    /** Dart has read [launchLink]: later taps go through home_widget. */
    private var linkTaken = false

    override fun onCreate(savedInstanceState: Bundle?) {
        launchLink = widgetLink(intent)
        super.onCreate(savedInstanceState)
        // Android 12+ fades its launch screen (the background colour alone)
        // out over the app: remove it at once, so the welcome screen shows
        // up whole instead of through a fade.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { view -> view.remove() }
        }
    }

    // The process was killed but the task kept: Android recreates the
    // activity with its first intent and delivers the widget's one here,
    // before Dart listens to home_widget.
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (!linkTaken) widgetLink(intent)?.let { launchLink = it }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "takeLaunchLink") {
                    result.success(launchLink)
                    launchLink = null
                    linkTaken = true
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, THEME_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "setNightMode") {
                    setNightMode(call.arguments as? String)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    /**
     * The app's theme ("light", "dark" or "system") as the app's own night
     * mode: Android 12+ then draws the launch screen in it, before Flutter
     * starts. Kept by the system across launches. Older versions: no such
     * setting, the launch screen follows the phone.
     */
    private fun setNightMode(mode: String?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        val nightMode = when (mode) {
            "light" -> UiModeManager.MODE_NIGHT_NO
            "dark" -> UiModeManager.MODE_NIGHT_YES
            else -> UiModeManager.MODE_NIGHT_AUTO // follow the phone
        }
        getSystemService(UiModeManager::class.java).setApplicationNightMode(nightMode)
    }

    private fun widgetLink(intent: Intent?): String? =
        if (intent?.action == WIDGET_LAUNCH_ACTION) intent.dataString else null

    companion object {
        private const val CHANNEL = "matumizi/launch"
        private const val THEME_CHANNEL = "matumizi/theme"
        private const val WIDGET_LAUNCH_ACTION = "es.antonborri.home_widget.action.LAUNCH"
    }
}

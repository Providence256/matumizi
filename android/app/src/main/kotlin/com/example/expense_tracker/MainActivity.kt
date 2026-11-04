package com.example.expense_tracker

import android.content.Intent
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
    }

    private fun widgetLink(intent: Intent?): String? =
        if (intent?.action == WIDGET_LAUNCH_ACTION) intent.dataString else null

    companion object {
        private const val CHANNEL = "expense_tracker/launch"
        private const val WIDGET_LAUNCH_ACTION = "es.antonborri.home_widget.action.LAUNCH"
    }
}

import Flutter
import UIKit
import flutter_local_notifications

// UIScene lifecycle (required by apps built with the iOS 27 SDK): the
// Flutter engine is created with the scene (FlutterSceneDelegate, see
// UIApplicationSceneManifest in Info.plist), so plugins are registered in
// didInitializeImplicitFlutterEngine rather than at launch.
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Plugins for the isolate that runs notification actions in the
    // background.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    // Notifications reach the plugins through FlutterAppDelegate.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}

import 'package:matumizi/src/app_bootstrap.dart';
import 'package:matumizi/src/app_bootstrap_fakes.dart';
import 'package:matumizi/src/app_bootstrap_firebase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

/// `--dart-define=DEMO=true`: the demo mode, with made-up data and no
/// Firebase, for the store captures (see app_bootstrap_fakes.dart). A
/// constant: in a normal build the demo code is left out of the app.
const _demo = bool.fromEnvironment('DEMO');

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Removed by WelcomeSplash once its logo is drawn: no blank frame between.
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  final appBootstrap = AppBootstrap();
  await appBootstrap.initCommon();
  final container = _demo
      ? await appBootstrap.createFakesProviderContainer()
      : await appBootstrap.createFirebaseProviderContainer();
  runApp(appBootstrap.createRootWidget(container: container));
  await appBootstrap.startServices(container);
}

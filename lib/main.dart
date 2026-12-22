import 'package:matumizi/src/app_bootstrap.dart';
import 'package:matumizi/src/app_bootstrap_firebase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Removed by WelcomeSplash once its logo is drawn: no blank frame between.
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  final appBootstrap = AppBootstrap();
  await appBootstrap.initCommon();
  final container = await appBootstrap.createFirebaseProviderContainer();
  runApp(appBootstrap.createRootWidget(container: container));
  await appBootstrap.startServices(container);
}

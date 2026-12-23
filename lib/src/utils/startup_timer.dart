import 'dart:developer';

import 'package:flutter/foundation.dart';

/// Runs [run], one of the start-up steps done before the first frame, and
/// times it: its duration goes to the log (name `Startup`) and to the
/// DevTools timeline. Debug and profile builds only; a release build just
/// runs the step.
///
/// To measure a cold start on a phone: `flutter run --profile
/// --trace-startup` (see README, "Start-up time").
Future<T> timeStartupStep<T>(String step, Future<T> Function() run) async {
  if (kReleaseMode) return run();
  final task = TimelineTask()..start('Startup: $step');
  final watch = Stopwatch()..start();
  try {
    return await run();
  } finally {
    task.finish();
    log('$step: ${watch.elapsedMilliseconds} ms', name: 'Startup');
  }
}

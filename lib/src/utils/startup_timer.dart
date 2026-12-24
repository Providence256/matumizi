import 'dart:developer';

import 'package:flutter/foundation.dart';

/// How long each start-up step took, in milliseconds, in the order they
/// ran: sent with the `startup` performance trace (app_bootstrap_firebase).
final startupSteps = <String, int>{};

/// Runs [run], one of the start-up steps done before the first frame, and
/// times it into [startupSteps]. In debug and profile builds its duration
/// also goes to the log (name `Startup`) and to the DevTools timeline.
///
/// To measure a cold start on a phone: `flutter run --profile
/// --trace-startup` (see README, "Start-up time").
Future<T> timeStartupStep<T>(String step, Future<T> Function() run) async {
  final task = kReleaseMode ? null : (TimelineTask()..start('Startup: $step'));
  final watch = Stopwatch()..start();
  try {
    return await run();
  } finally {
    startupSteps[step] = watch.elapsedMilliseconds;
    task?.finish();
    if (!kReleaseMode) {
      log('$step: ${watch.elapsedMilliseconds} ms', name: 'Startup');
    }
  }
}

/// [startupSteps] as performance metrics: `app_check_ms`...
Map<String, int> startupMetrics() => {
  for (final MapEntry(:key, :value) in startupSteps.entries)
    '${key.toLowerCase().replaceAll(' ', '_')}_ms': value,
};

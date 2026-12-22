import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'launch_theme_repository.g.dart';

/// Gives the app's theme to Android, so that its launch screen (drawn by
/// the system before Flutter starts) is light or dark like the app, not
/// like the phone. Android 12+ only (MainActivity); elsewhere the launch
/// screen follows the phone and the welcome screen blends from it.
class LaunchThemeRepository {
  const LaunchThemeRepository(this._logger);

  final ErrorLogger _logger;

  static const _channel = MethodChannel('matumizi/theme');

  Future<void> apply(ThemeMode mode) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('setNightMode', mode.name);
    } on MissingPluginException catch (e, st) {
      // Tests, or a host without the channel: the launch screen keeps the
      // phone's mode.
      _logger.logError(e, st, message: 'Launch screen theme', expected: true);
    } on PlatformException catch (e, st) {
      _logger.logError(e, st, message: 'Launch screen theme');
    }
  }
}

@Riverpod(keepAlive: true)
LaunchThemeRepository launchThemeRepository(Ref ref) =>
    LaunchThemeRepository(ref.watch(errorLoggerProvider));

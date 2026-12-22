import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens web pages and emails outside the app. Replaced by a fake in tests.
class LinkLauncher {
  const LinkLauncher([this._logger = const ErrorLogger()]);

  final ErrorLogger _logger;

  /// Web pages open in the in-app browser (Safari View Controller, Chrome
  /// Custom Tabs), emails in the mail app. False if nothing could open it,
  /// e.g. no mail app installed (always the case on the iOS simulator).
  Future<bool> open(Uri uri) async {
    try {
      final opened = await launchUrl(uri);
      if (!opened) {
        _logger.logError(
          'No app can open ${uri.scheme} links',
          null,
          message: 'Open link',
          expected: true,
        );
      }
      return opened;
    } on Exception catch (e, st) {
      // E.g. MissingPluginException when the app was hot-restarted after
      // adding url_launcher, without being rebuilt.
      _logger.logError(e, st, message: 'Open link');
      return false;
    }
  }
}

final linkLauncherProvider = Provider<LinkLauncher>(
  (ref) => LinkLauncher(ref.watch(errorLoggerProvider)),
);

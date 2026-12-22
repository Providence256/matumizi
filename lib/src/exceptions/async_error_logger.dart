import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';

/// Logs every error of a provider: one that throws while building, and a
/// controller whose state becomes an [AsyncError] (a failed save). Riverpod
/// reports both through [providerDidFail], once each.
/// Registered on the app's [ProviderContainer] (app_bootstrap_firebase.dart).
final class AsyncErrorLogger extends ProviderObserver {
  const AsyncErrorLogger(this._logger);

  final ErrorLogger _logger;

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    _log(context, error, stackTrace);
  }

  void _log(ProviderObserverContext context, Object error, StackTrace stack) {
    if (error is AppException) {
      _logger.logAppException(error);
    } else {
      _logger.logError(
        error,
        stack,
        message:
            'Provider ${context.provider.name ?? context.provider.runtimeType}',
      );
    }
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/exceptions/async_error_logger.dart';
import 'package:matumizi/src/exceptions/error_logger.dart';

class RecordingLogger extends ErrorLogger {
  final errors = <Object>[];
  final appExceptions = <AppException>[];

  @override
  void logError(
    Object error,
    StackTrace? stackTrace, {
    required String message,
    bool expected = false,
  }) => errors.add(error);

  @override
  void logAppException(AppException exception) => appExceptions.add(exception);
}

class SaveController extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<void> fail(Object error) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => throw error);
  }
}

final saveProvider = AsyncNotifierProvider<SaveController, void>(
  SaveController.new,
);

final brokenProvider = Provider<int>((ref) => throw StateError('broken'));

void main() {
  late RecordingLogger logger;
  late ProviderContainer container;

  setUp(() {
    logger = RecordingLogger();
    container = ProviderContainer(observers: [AsyncErrorLogger(logger)]);
    addTearDown(container.dispose);
  });

  test('a failed save is logged once', () async {
    container.listen(saveProvider, (_, _) {});
    await container.read(saveProvider.future);

    await container.read(saveProvider.notifier).fail(StateError('disk full'));

    expect(logger.errors, hasLength(1));
    expect(logger.errors.single, isA<StateError>());
  });

  test('an error shown to the user is kept as an AppException', () async {
    container.listen(saveProvider, (_, _) {});
    await container.read(saveProvider.future);

    await container
        .read(saveProvider.notifier)
        .fail(AppException.insufficientBalance);

    expect(logger.errors, isEmpty);
    expect(logger.appExceptions, [AppException.insufficientBalance]);
  });

  test('a provider that throws while building is logged', () {
    expect(() => container.read(brokenProvider), throwsA(anything));
    expect(logger.errors, hasLength(1));
  });
}

import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'analytics_enabled_controller.g.dart';

/// The "Usage statistics" switch in Settings.
@Riverpod(name: 'analyticsEnabledProvider')
class AnalyticsEnabledController extends _$AnalyticsEnabledController {
  @override
  bool build() => ref.watch(analyticsServiceProvider).enabled;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(analyticsServiceProvider).setEnabled(enabled);
  }
}

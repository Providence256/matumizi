import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/application/reports_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'overview_providers.g.dart';

/// Month shown on the Overview screen (first day of the month).
@Riverpod(keepAlive: true, name: 'selectedMonthProvider')
class SelectedMonthController extends _$SelectedMonthController {
  @override
  DateTime build() => currentMonth();

  /// Never past the current month: there is nothing to show yet.
  void select(DateTime month) {
    final current = currentMonth();
    final first = DateTime(month.year, month.month);
    state = first.isAfter(current) ? current : first;
  }
}

/// The period shown on the Overview (ending with [selectedMonthProvider]).
@Riverpod(keepAlive: true, name: 'overviewPeriodProvider')
class OverviewPeriodController extends _$OverviewPeriodController {
  @override
  OverviewPeriod build() => OverviewPeriod.month;

  void select(OverviewPeriod period) => state = period;
}

/// Bars or lines on the Overview chart.
@Riverpod(keepAlive: true, name: 'chartStyleProvider')
class ChartStyleController extends _$ChartStyleController {
  @override
  ChartStyle build() => ChartStyle.bars;

  void select(ChartStyle style) => state = style;
}

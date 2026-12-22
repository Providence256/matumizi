import 'package:flutter/material.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/chart_series.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/income_expense_donut.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/period_bar_chart.dart';
import 'package:matumizi/src/features/overview/presentation/widgets/period_line_chart.dart';

/// Income vs expenses over the period, in the chosen [style]: bars or lines
/// (per week for a single month, per month otherwise), or a donut.
class BarChartWidget extends StatelessWidget {
  const BarChartWidget({
    super.key,
    required this.report,
    required this.currency,
    this.style = ChartStyle.bars,
  });

  final PeriodReport report;
  final Currency currency;
  final ChartStyle style;

  @override
  Widget build(BuildContext context) {
    if (style == ChartStyle.pie) {
      return IncomeExpenseDonut(report: report, currency: currency);
    }
    final series = ChartSeries.of(report);
    return SizedBox(
      height: 250,
      child: MediaQuery.withNoTextScaling(
        // Drawn from zero first, so the bars (or lines) rise when shown.
        child: GrowIn(
          builder: (context, grown) => style == ChartStyle.line
              ? PeriodLineChart(
                  series: series,
                  currency: currency,
                  grown: grown,
                )
              : PeriodBarChart(
                  series: series,
                  currency: currency,
                  grown: grown,
                ),
        ),
      ),
    );
  }
}

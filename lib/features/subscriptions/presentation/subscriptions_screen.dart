import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/empty_screen_widget.dart';
import 'package:expense_tracker/common/widgets/hero_card.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/core/application/exchange_rate_service.dart';
import 'package:expense_tracker/core/utils/convert_currency_helper.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/core/utils/readable_color.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/recurring/data/recurring_repository.dart';
import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/features/subscriptions/domain/subscription_costs.dart';
import 'package:expense_tracker/l10n/enum_labels.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

typedef SubscriptionsOverview = ({
  List<RecurringTransaction> running,
  List<RecurringTransaction> paused,
  double monthly,
  int unconverted,
  Currency currency,
});

/// Running and paused subscriptions, and what the running ones cost per
/// month in the default currency.
final subscriptionsOverviewProvider =
    Provider.autoDispose<AsyncValue<SubscriptionsOverview>>((ref) {
      final currency = ref.watch(defaultCurrencyProvider);
      final rates =
          ref.watch(exchangeRatesProvider(currency.code)).value?.rates ??
          const <String, double>{};
      return ref.watch(recurringListProvider).whenData((series) {
        final running = upcomingSubscriptions(series);
        final total = monthlyTotal(
          running,
          (s, amount) => CurrencyConverter.convert(
            amount: amount,
            rates: rates,
            from: s.accountCurrency.code,
            to: currency.code,
          ),
        );
        return (
          running: running,
          paused: [
            for (final s in series)
              if (isSubscription(s) && !s.isActive) s,
          ],
          monthly: total.monthly,
          unconverted: total.unconverted,
          currency: currency,
        );
      });
    });

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  /// Opens "Add transaction" with "Repeat: every month" already chosen.
  static void addSubscription(BuildContext context) => context.pushNamed(
    AppRoute.transaction.name,
    extra: RecurrenceFrequency.monthly,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.subscriptionsTitle,
          style: theme.textTheme.headlineSmall,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => addSubscription(context),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(l10n.addSubscription),
      ),
      body: ref
          .watch(subscriptionsOverviewProvider)
          .when(
            data: (overview) {
              if (overview.running.isEmpty && overview.paused.isEmpty) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 100),
                  child: EmptyScreenWidget(
                    title: l10n.noSubscriptions,
                    subTitle: l10n.noSubscriptionsSubtitle,
                    icon: Iconsax.receipt_2,
                  ),
                );
              }
              final now = DateTime.now();
              return ListView(
                // Bottom padding keeps the last row above the button.
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: [
                  _Summary(overview: overview),
                  if (overview.unconverted > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        l10n.subscriptionsNotCounted(overview.unconverted),
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  for (final (i, s) in overview.running.indexed)
                    FadeSlideIn(
                      index: i + 1,
                      child: _SubscriptionTile(series: s, now: now),
                    ),
                  if (overview.paused.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                      child: Text(
                        l10n.subscriptionsPaused,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    for (final s in overview.paused)
                      Opacity(
                        opacity: 0.55,
                        child: _SubscriptionTile(series: s, now: now),
                      ),
                  ],
                ],
              );
            },
            error: (e, _) => Center(child: Text(errorMessage(e, l10n))),
            loading: () => SkeletonList.cards(count: 5, height: 76),
          ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.overview});

  final SubscriptionsOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    String format(double v) => MoneyFormat.format(v, overview.currency);

    return HeroCard(
      colors: HeroColors.subscriptions,
      icon: Iconsax.receipt_2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(l10n.subscriptionsPerMonth, style: text.heroLabel),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AnimatedAmount(
              value: overview.monthly,
              format: format,
              style: text.heroAmount,
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final label in [
                l10n.subscriptionsPerYear(format(overview.monthly * 12)),
                l10n.subscriptionsActive(overview.running.length),
              ])
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(label, style: text.heroCaption),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubscriptionTile extends ConsumerWidget {
  const _SubscriptionTile({required this.series, required this.now});

  final RecurringTransaction series;
  final DateTime now;

  String _when(AppLocalizations l10n) {
    if (!series.isActive) return l10n.seriesPaused;
    final days = daysUntil(series, now);
    if (days <= 0) return l10n.chargeToday;
    if (days == 1) return l10n.chargeTomorrow;
    if (days <= 7) return l10n.chargeInDays(days);
    return l10n.nextOn(DateFormat.MMMd().format(series.nextDue));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final category = ref.watch(categoryByIdProvider(series.categoryId));
    final color = (category?.iconColor ?? Colors.grey).readable(context);
    final comment = series.comment?.trim() ?? '';
    final soon = series.isActive && daysUntil(series, now) <= 1;
    final monthlyNote =
        series.frequency == RecurrenceFrequency.monthly && series.interval == 1
        ? null
        : l10n.perMonthApprox(
            MoneyFormat.format(monthlyCost(series), series.accountCurrency),
          );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () =>
              context.pushNamed(AppRoute.editRecurring.name, extra: series),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: soon
                    ? theme.colorScheme.secondary
                    : theme.colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: category == null
                      ? Icon(Iconsax.receipt_2, color: color)
                      : SvgPicture.asset(
                          category.iconName,
                          height: 24,
                          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                        ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        comment.isNotEmpty
                            ? comment
                            : category?.displayTitle(l10n) ?? '',
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${series.frequency.every(l10n, series.interval)} · ${_when(l10n)}',
                        style: theme.textTheme.titleSmall!.copyWith(
                          color: soon
                              ? theme.colorScheme.secondary
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          MoneyFormat.format(
                            series.amountInAccountCurr,
                            series.accountCurrency,
                          ),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      if (monthlyNote != null)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            monthlyNote,
                            style: theme.textTheme.labelSmall!.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:clock/clock.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/empty_screen_widget.dart';
import 'package:matumizi/src/common_widgets/hero_card.dart';
import 'package:matumizi/src/common_widgets/item_card.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/utils/convert_currency_helper.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/utils/readable_color.dart';
import 'package:matumizi/src/features/category/data/category_repository.dart';
import 'package:matumizi/src/features/category/domain/category_title.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/subscriptions/domain/subscription_costs.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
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
        foregroundColor: context.palette.onAccent,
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
              final now = clock.now();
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
                          color: context.palette.caution,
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
    String format(double v) => MoneyFormat.format(v, overview.currency);

    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(l10n.subscriptionsPerMonth, style: context.textStyles.heroLabel),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AnimatedAmount(
              value: overview.monthly,
              format: format,
              style: context.textStyles.heroAmount,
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
                    color: context.palette.onAccent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(label, style: context.textStyles.heroCaption),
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
    final color = (category?.iconColor ?? context.palette.neutral).readable(
      context,
    );
    final comment = series.comment?.trim() ?? '';
    final soon = series.isActive && daysUntil(series, now) <= 1;
    final monthlyNote =
        series.frequency == RecurrenceFrequency.monthly && series.interval == 1
        ? null
        : l10n.perMonthApprox(
            MoneyFormat.format(monthlyCost(series), series.accountCurrency),
          );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ItemCard(
        onTap: () =>
            context.pushNamed(AppRoute.editRecurring.name, extra: series),
        color: color,
        highlighted: soon,
        highlightColor: theme.colorScheme.secondary,
        badge: category == null
            ? const Icon(Iconsax.receipt_2)
            : SvgPicture.asset(
                category.iconName,
                height: 22,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
        title: comment.isNotEmpty
            ? comment
            : category?.displayTitle(l10n) ?? '',
        subtitle:
            '${series.frequency.every(l10n, series.interval)} · ${_when(l10n)}',
        subtitleColor: soon ? theme.colorScheme.secondary : null,
        trailing: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.32,
          ),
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
                  style: context.textStyles.itemAmountLarge,
                ),
              ),
              if (monthlyNote != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(monthlyNote, style: context.textStyles.itemMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

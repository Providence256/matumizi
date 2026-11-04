import 'package:expense_tracker/common/widgets/animations.dart';
import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/common/widgets/empty_screen_widget.dart';
import 'package:expense_tracker/common/widgets/hero_card.dart';
import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/debts/data/debts_repository.dart';
import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/features/debts/presentation/widgets/debt_card.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

/// Money lent ("Owed to me") and borrowed ("I owe"), one tab each.
class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen>
    with SingleTickerProviderStateMixin {
  late final _tabController = TabController(length: 2, vsync: this);

  static const _directions = [DebtDirection.lent, DebtDirection.borrowed];

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.debtsTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              tooltip: l10n.newDebt,
              // A new debt in the direction of the open tab.
              onPressed: () => context.pushNamed(
                AppRoute.debt.name,
                extra: _directions[_tabController.index],
              ),
              icon: const Icon(Iconsax.add_square),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.debtsLent),
            Tab(text: l10n.debtsBorrowed),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [for (final d in _directions) _DebtList(direction: d)],
      ),
    );
  }
}

class _DebtList extends ConsumerWidget {
  const _DebtList({required this.direction});

  final DebtDirection direction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = DateTime.now();

    return ref
        .watch(debtsProvider)
        .when(
          data: (all) {
            final debts = [
              for (final d in all)
                if (d.debt.direction == direction) d,
            ];
            if (debts.isEmpty) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
                child: Column(
                  spacing: 20,
                  children: [
                    EmptyScreenWidget(
                      title: direction == DebtDirection.lent
                          ? l10n.noDebtsLent
                          : l10n.noDebtsBorrowed,
                      subTitle: l10n.noDebtsSubtitle,
                      icon: Iconsax.people,
                    ),
                    FilledButton.icon(
                      onPressed: () => context.pushNamed(
                        AppRoute.debt.name,
                        extra: direction,
                      ),
                      icon: const Icon(Iconsax.add),
                      label: Text(l10n.newDebt),
                    ),
                  ],
                ),
              );
            }

            // Still owed first, closest due date first; paid back at the end.
            final open = [
              for (final d in debts)
                if (!d.isSettled) d,
            ]..sort(_byDueDate);
            final settled = [
              for (final d in debts)
                if (d.isSettled) d,
            ];
            final totals = remainingByCurrency(debts, direction);

            Widget card(DebtProgress d, int index) => FadeSlideIn(
              index: index,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DebtCard(
                  progress: d,
                  now: now,
                  onTap: () => context.pushNamed(
                    AppRoute.debtDetails.name,
                    extra: d.debt.id,
                  ),
                ),
              ),
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              children: [
                if (totals.isNotEmpty)
                  _Total(direction: direction, totals: totals, debts: debts),
                for (final (i, d) in open.indexed) card(d, i + 1),
                if (settled.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                    child: Text(
                      l10n.debtSettled,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (final (i, d) in settled.indexed)
                    card(d, open.length + i + 2),
                ],
              ],
            );
          },
          error: (e, _) => Center(child: Text(errorMessage(e, l10n))),
          loading: () => SkeletonList.cards(height: 80),
        );
  }

  static int _byDueDate(DebtProgress a, DebtProgress b) {
    final da = a.dueDate, db = b.dueDate;
    if (da == null && db == null) return b.debt.date.compareTo(a.debt.date);
    if (da == null) return 1;
    if (db == null) return -1;
    return da.compareTo(db);
  }
}

/// "Still to receive: 120,00 € · 30,00 $".
class _Total extends StatelessWidget {
  const _Total({
    required this.direction,
    required this.totals,
    required this.debts,
  });

  final DebtDirection direction;
  final Map<String, double> totals;
  final List<DebtProgress> debts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Currency currencyOf(String code) =>
        debts.firstWhere((d) => d.debt.currency.code == code).debt.currency;
    final text = Theme.of(context).textTheme;
    final lent = direction == DebtDirection.lent;
    final entries = totals.entries.toList();
    final first = entries.first;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: HeroCard(
        colors: lent ? HeroColors.income : HeroColors.expense,
        icon: lent ? Iconsax.money_recive : Iconsax.money_send,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              lent ? l10n.glanceToReceive : l10n.glanceToPay,
              style: text.heroLabel,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AnimatedAmount(
                value: first.value,
                format: (v) => MoneyFormat.format(v, currencyOf(first.key)),
                style: text.heroAmount,
              ),
            ),
            // Other currencies are not added up: listed under.
            if (entries.length > 1)
              Text(
                [
                  for (final e in entries.skip(1))
                    '+ ${MoneyFormat.format(e.value, currencyOf(e.key))}',
                ].join('  '),
                style: text.heroCaption,
              ),
          ],
        ),
      ),
    );
  }
}

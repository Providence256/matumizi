import 'package:matumizi/src/routing/app_layout.dart';
import 'package:matumizi/src/common_widgets/word_safe_text.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/utils/money_format.dart';
import 'package:matumizi/src/features/budget/presentation/budget_providers.dart';
import 'package:matumizi/src/features/home/presentation/amounts_hidden_controller.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matumizi/src/features/home/presentation/widgets/gradient_bar.dart';
import 'package:matumizi/src/features/home/presentation/widgets/dashboard_card.dart';

class MonthlyBudgetCard extends ConsumerWidget {
  const MonthlyBudgetCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hidden = ref.watch(amountsHiddenProvider);
    // Every monthly budget added up.
    final total = ref.watch(monthlyBudgetTotalProvider);

    if (total == null) {
      return DashboardCard(
        onTap: () => context.openDetail(AppRoute.newBudget.name),
        child: EmptyCardContent(
          title: l10n.homeMonthlyBudget,
          text: l10n.glanceStartBudget,
          action: l10n.createABudget,
        ),
      );
    }

    return DashboardCard(
      onTap: () => context.goNamed(AppRoute.budgets.name),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 12,
            children: [
              // Two lines with large text, rather than "Budget du …".
              Expanded(
                child: WordSafeText(
                  l10n.homeMonthlyBudget,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: dashboardTitleStyle(theme),
                ),
              ),
              AnimatedValue(
                value: total.ratio,
                builder: (context, shown) => Text(
                  '${(shown * 100).round()}%',
                  style: dashboardTitleStyle(theme).copyWith(
                    color: total.exceeded ? context.palette.dismiss : null,
                  ),
                ),
              ),
            ],
          ),
          GradientBar(value: total.ratio),
          Text(
            hidden
                ? hiddenAmount
                : l10n.homeBudgetSpentOf(
                    MoneyFormat.format(total.spent, total.currency),
                    MoneyFormat.format(total.limit, total.currency),
                  ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: dashboardMutedStyle(context),
          ),
        ],
      ),
    );
  }
}

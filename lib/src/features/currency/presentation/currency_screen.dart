import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:matumizi/src/common_widgets/search_app_bar.dart';
import 'package:matumizi/src/common_widgets/skeleton.dart';
import 'package:matumizi/src/utils/search_text.dart';
import 'package:matumizi/src/features/currency/presentation/currency_screen_args.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class CurrencyScreen extends ConsumerStatefulWidget {
  const CurrencyScreen({super.key, required this.args});
  final CurrencyScreenArgs args;
  @override
  ConsumerState<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends ConsumerState<CurrencyScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _title => switch (widget.args.mode) {
    CurrencyScreenMode.defaultCurrency => context.l10n.currencyDefault,
    CurrencyScreenMode.transaction => context.l10n.currencyTransaction,
    CurrencyScreenMode.account => context.l10n.currencyAccount,
    CurrencyScreenMode.budget => context.l10n.currencyBudget,
    CurrencyScreenMode.goal => context.l10n.currencyGoal,
    CurrencyScreenMode.debt => context.l10n.currencyDebt,
  };

  void _onCurrencySelected(Currency currency) {
    widget.args.onSelect?.call(currency);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SearchAppBar(
        title: _title,
        hint: context.l10n.searchCurrency,
        controller: _controller,
        onChanged: (_) => setState(() {}),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            if (widget.args.mode == CurrencyScreenMode.defaultCurrency)
              Text(
                context.l10n.selectDefaultCurrency,
                style: Theme.of(context).textTheme.titleLarge,
              ),

            CurrencyGrid(
              searchQuery: _controller,
              selectedCurrency: widget.args.selectedCurrency,
              onTap: _onCurrencySelected,
            ),
          ],
        ),
      ),
    );
  }
}

class CurrencyGrid extends ConsumerWidget {
  const CurrencyGrid({
    super.key,
    required this.onTap,
    this.selectedCurrency,
    this.searchQuery,
  });

  final ValueChanged<Currency> onTap;
  final Currency? selectedCurrency;
  final TextEditingController? searchQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currenciesAsync = ref.watch(currenciesProvider);

    return currenciesAsync.when(
      data: (currencies) {
        final query = searchQuery?.text ?? '';
        // Case and accents ignored: "dollar" finds "Dóllar".
        final filtered = currencies
            .where(
              (c) =>
                  matchesSearch(c.code, query) || matchesSearch(c.name, query),
            )
            .toList();
        if (filtered.isEmpty) {
          return Center(child: Text(context.l10n.noCurrenciesFound));
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final currency = filtered[index];
            final isSelected = currency.code == selectedCurrency?.code;

            return CurrencyTile(
              currency: currency,
              isSelected: isSelected,
              onTap: () => onTap(currency),
            );
          },
        );
      },
      error: (e, st) => Center(child: Text(errorMessage(e, context.l10n))),
      loading: () => const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: SkeletonList(count: 10),
      ),
    );
  }
}

class CurrencyTile extends StatelessWidget {
  const CurrencyTile({
    super.key,
    required this.currency,
    required this.isSelected,
    required this.onTap,
  });

  final Currency currency;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedSurface(
        color: context.palette
            .tint(primary, Tint.selectedRow)
            .withValues(alpha: isSelected ? null : 0),
        radius: 16,
        side: BorderSide(
          color: isSelected
              ? primary.withValues(alpha: 0.6)
              : (context.palette.cardBorder),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              spacing: 12,
              children: [
                // The flag in a soft square.
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.palette.control,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    currency.flag ?? '',
                    style: context.textStyles.flag,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      Text(
                        currency.code,
                        style: context.textStyles.itemTitleSmall.copyWith(
                          color: isSelected ? primary : null,
                        ),
                      ),
                      Text(
                        currency.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.itemMuted,
                      ),
                    ],
                  ),
                ),
                AnimatedScale(
                  scale: isSelected ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  child: Icon(Iconsax.tick_circle5, color: primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:expense_tracker/features/currency/presentation/currency_screen_args.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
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
  bool _showSearchInput = false;
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleInputVisibility() {
    setState(() {
      _showSearchInput = !_showSearchInput;

      if (!_showSearchInput) {
        _controller.clear();
      }
    });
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
      appBar: _showSearchInput ? _searchAppBar : _defaultAppBar,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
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

  AppBar get _defaultAppBar => AppBar(
    title: Text(_title, style: Theme.of(context).textTheme.headlineSmall),
    actions: [
      IconButton(
        onPressed: _toggleInputVisibility,
        icon: Icon(Iconsax.search_normal),
      ),
    ],
  );

  AppBar get _searchAppBar => AppBar(
    leading: IconButton(
      onPressed: _toggleInputVisibility,
      icon: Icon(Icons.arrow_back),
    ),
    title: TextFormField(
      controller: _controller,
      autofocus: true,
      onChanged: (_) => setState(() {}),
      style: TextStyle(fontSize: 15, fontWeight: FontWeight.normal),
      decoration: InputDecoration(
        labelText: context.l10n.searchCurrency,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        prefixIcon: Icon(Iconsax.search_normal, size: 18),
      ),
    ),
  );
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
        final query = searchQuery?.text.trim().toLowerCase() ?? '';

        final filtered = query.isEmpty
            ? currencies
            : currencies
                  .where(
                    (c) =>
                        c.code.toLowerCase().contains(query) ||
                        c.name.toLowerCase().contains(query),
                  )
                  .toList();
        if (filtered.isEmpty) {
          return Center(child: Text(context.l10n.noCurrenciesFound));
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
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
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            height: 35,
            padding: EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              spacing: 10,
              children: [
                Text(currency.flag!),
                Text(
                  currency.code,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Expanded(
                  child: Text(
                    currency.name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
              ],
            ),
          ),
        ),
        Divider(color: Theme.of(context).colorScheme.outline),
      ],
    );
  }
}

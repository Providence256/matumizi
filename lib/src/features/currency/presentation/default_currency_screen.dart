import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/features/currency/presentation/currency_screen.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class DefaultCurrencyScreen extends ConsumerStatefulWidget {
  const DefaultCurrencyScreen({super.key});

  @override
  ConsumerState<DefaultCurrencyScreen> createState() =>
      _DefaultCurrencyScreenState();
}

class _DefaultCurrencyScreenState extends ConsumerState<DefaultCurrencyScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultCurrency = ref.watch(defaultCurrencyProvider);
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(context.l10n.chooseDefaultCurrency),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            child: TextFormField(
              controller: _controller,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: context.l10n.searchCurrency,
                prefixIcon: const Icon(Iconsax.search_normal, size: 20),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: CurrencyGrid(
          searchQuery: _controller,
          selectedCurrency: defaultCurrency,
          onTap: (currency) {
            ref
                .read(defaultCurrencyProvider.notifier)
                .updateDefaultCurrency(currency);
          },
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: () {
            context.goNamed(AppRoute.defaultAccount.name);
          },
          child: Text(context.l10n.next),
        ),
      ),
    );
  }
}

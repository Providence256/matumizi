import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/features/currency/presentation/currency_screen.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:expense_tracker/service/currency_service.dart';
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
          preferredSize: Size.fromHeight(70),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            child: TextFormField(
              controller: _controller,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: context.l10n.searchCurrency,
                hintStyle: TextStyle(fontWeight: FontWeight.normal),
                prefixIcon: Icon(Iconsax.search_normal, size: 20),
                filled: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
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
        padding: EdgeInsets.all(20),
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

import 'package:expense_tracker/constants/app_assets.dart';
import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:expense_tracker/routing/app_router.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:uuid/uuid.dart';

class DefaultAccountScreen extends ConsumerStatefulWidget {
  const DefaultAccountScreen({super.key});

  @override
  ConsumerState<DefaultAccountScreen> createState() =>
      _DefaultAccountScreenState();
}

class _DefaultAccountScreenState extends ConsumerState<DefaultAccountScreen> {
  final _controller = TextEditingController();

  String get inputText => _controller.text.trim();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _saving = false;

  Future<void> _createMainAccount() async {
    if (_saving) return;
    setState(() => _saving = true);

    final account = Account(
      id: Uuid().v1(),
      name: context.l10n.mainAccount,
      currency: ref.read(defaultCurrencyProvider),
      // Accept "12,50" as well as "12.50".
      balance: double.tryParse(inputText.replaceAll(',', '.')) ?? 0.0,
      iconName: AppAssets.moneyBag,
      iconColor: AppColors.primaryColor,
      isDefault: true,
    );

    try {
      final dataStore = ref.read(dataStoreProvider);
      // The user's accounts arrived from another phone meanwhile: no
      // second "Main account".
      if (!dataStore.didAddFirstAccount()) {
        await dataStore.createAccount(account);
      }
      // Set the flag only once the account exists: the router redirect
      // reacts to it and leaves the setup flow.
      await dataStore.setDidAddFirstAccount(true);
      if (mounted) context.goNamed(AppRoute.home.name);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      toastification.show(
        type: ToastificationType.error,
        style: ToastificationStyle.fillColored,
        title: Text(
          context.l10n.errorCouldNotCreateAccount(
            errorMessage(e, context.l10n),
          ),
        ),
        autoCloseDuration: const Duration(seconds: 4),
        alignment: Alignment.bottomRight,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultCurrency = ref.watch(defaultCurrencyProvider);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.l10n.enterMainBalance,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                Text(
                  context.l10n.addMoreAccountsLater,
                  style: Theme.of(context).textTheme.titleSmall,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 30),
                Row(
                  spacing: 20,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(width: 50),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(hintText: '0.00'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        defaultCurrency.code,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _saving ? null : _createMainAccount,
          child: Text(context.l10n.next),
        ),
      ),
    );
  }
}

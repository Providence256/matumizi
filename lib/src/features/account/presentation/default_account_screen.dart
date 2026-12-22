import 'package:matumizi/src/features/account/presentation/widgets/account_card_carousel.dart';
import 'package:matumizi/src/features/account/presentation/widgets/account_bank_card.dart';
import 'package:matumizi/src/common_widgets/animations.dart';
import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/localization/error_messages.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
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
      id: const Uuid().v1(),
      name: context.l10n.mainAccount,
      currency: ref.read(defaultCurrencyProvider),
      // Accept "12,50" as well as "12.50".
      balance: double.tryParse(inputText.replaceAll(',', '.')) ?? 0.0,
      iconName: AppAssets.moneyBag,
      iconColor: context.palette.brand,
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
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.enterMainBalance,
                    style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.addMoreAccountsLater,
                    style: context.textStyles.itemMutedLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  // The main account's card, its balance following the
                  // amount typed.
                  FadeSlideIn(
                    child: SizedBox(
                      height: AccountCardCarousel.height,
                      child: AccountBankCard(
                        account: Account(
                          id: 'preview',
                          name: context.l10n.mainAccount,
                          currency: defaultCurrency,
                          balance:
                              double.tryParse(inputText.replaceAll(',', '.')) ??
                              0,
                          iconName: AppAssets.moneyBag,
                          iconColor: context.palette.brand,
                          isDefault: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: '0.00',
                            hintStyle: Theme.of(context)
                                .inputDecorationTheme
                                .hintStyle
                                ?.merge(
                                  context.textStyles.amountInputLarge.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                          ),
                          style: context.textStyles.amountInputLarge,
                        ),
                      ),
                      Container(
                        height: 58,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          defaultCurrency.code,
                          style: context.textStyles.currencyCode.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _saving ? null : _createMainAccount,
          child: Text(context.l10n.next),
        ),
      ),
    );
  }
}

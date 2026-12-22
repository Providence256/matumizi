import 'package:matumizi/src/theme/theme_x.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/currency_amount_field.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AmountSection extends ConsumerStatefulWidget {
  const AmountSection({
    super.key,
    required this.onAmountChanged,
    required this.onReferenceAmountChanged,
    this.accountCurrency,
    this.currency,
    required this.needsConversion,
    this.referenceAmount,
    this.onCurrencyTap,
    required this.amountController,
    required this.referenceAmountController,
    this.autoFillReference = true,
    this.ratesDate,
  });

  final Function(double?) onAmountChanged;
  final Function(double?) onReferenceAmountChanged;
  final Currency? currency;
  final Currency? accountCurrency;
  final bool needsConversion;
  final double? referenceAmount;
  final VoidCallback? onCurrencyTap;
  final TextEditingController amountController;
  final TextEditingController referenceAmountController;

  /// Whether to overwrite the converted amount with [referenceAmount] (the
  /// value at today's rate). Turned off while editing until the user changes
  /// the amount, so the amount originally recorded is kept.
  final bool autoFillReference;

  /// The day of the rates used for the conversion, when they are out of
  /// date (offline): said under the converted amount.
  final DateTime? ratesDate;

  @override
  ConsumerState<AmountSection> createState() => _AmountSectionState();
}

class _AmountSectionState extends ConsumerState<AmountSection> {
  @override
  void didUpdateWidget(AmountSection old) {
    super.didUpdateWidget(old);

    if (widget.autoFillReference &&
        widget.referenceAmount != old.referenceAmount &&
        widget.referenceAmount != null) {
      final text = widget.referenceAmount!.toStringAsFixed(2);
      if (widget.referenceAmountController.text != text) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          widget.referenceAmountController.text = text;
          widget.onReferenceAmountChanged(widget.referenceAmount);
        });
      }
    }

    // Clear only when a currency already chosen is changed: amounts typed in
    // the old currency no longer make sense. Choosing the first currency
    // (or loading a transaction to edit) keeps them.
    final currencyChanged =
        old.currency != null && widget.currency?.code != old.currency?.code;
    final accountCurrencyChanged =
        old.accountCurrency != null &&
        widget.accountCurrency?.code != old.accountCurrency?.code;
    if (currencyChanged || accountCurrencyChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.amountController.clear();
        widget.referenceAmountController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultCurrency = ref.watch(defaultCurrencyProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          context.l10n.amount,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        CurrencyAmountField(
          controller: widget.amountController,
          currency: widget.currency?.code ?? defaultCurrency.code,
          onChanged: (v) => widget.onAmountChanged(double.tryParse(v)),
          onCurrencyTap: widget.onCurrencyTap,
        ),
        if (widget.needsConversion)
          CurrencyAmountField(
            controller: widget.referenceAmountController,
            currency: widget.accountCurrency?.code ?? defaultCurrency.code,
            onChanged: (v) =>
                widget.onReferenceAmountChanged(double.tryParse(v)),
            isEnabled: true,
          ),
        if (widget.needsConversion && widget.ratesDate != null)
          StaleRatesNote(date: widget.ratesDate!),
      ],
    );
  }
}

/// "Taux du 12 déc. 2026 (hors ligne)": the conversion uses old rates.
class StaleRatesNote extends StatelessWidget {
  const StaleRatesNote({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final style = context.textStyles.itemMuted;
    return Row(
      spacing: 6,
      children: [
        Icon(Iconsax.cloud_cross, size: 16, color: style.color),
        Expanded(
          child: Text(
            context.l10n.ratesFrom(DateFormat.yMMMd().format(date)),
            style: style,
          ),
        ),
      ],
    );
  }
}

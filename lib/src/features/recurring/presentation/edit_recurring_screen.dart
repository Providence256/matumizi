import 'package:clock/clock.dart';
import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/features/recurring/presentation/recurring_controller.dart';
import 'package:matumizi/src/common_widgets/animated_choice_chip.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/custom_dialog.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/currency_amount_field.dart';
import 'package:matumizi/src/localization/enum_labels.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';

/// Changes a series for its next occurrences: amount, rule, end, pause, or
/// stops it. Transactions already recorded are never changed.
class EditRecurringScreen extends ConsumerStatefulWidget {
  const EditRecurringScreen({super.key, required this.series});

  final RecurringTransaction series;

  @override
  ConsumerState<EditRecurringScreen> createState() =>
      _EditRecurringScreenState();
}

class _EditRecurringScreenState extends ConsumerState<EditRecurringScreen> {
  late final _amount = TextEditingController(
    text: widget.series.amountInAccountCurr.toStringAsFixed(2),
  );
  late RecurrenceFrequency _frequency = widget.series.frequency;
  late int _interval = widget.series.interval;
  late DateTime? _endDate = widget.series.endDate;
  late bool _isActive = widget.series.isActive;
  String? _amountError;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final amount = double.tryParse(_amount.text.replaceAll(',', '.'));
    if (amount == null || amount < 0.01) {
      setState(() => _amountError = l10n.errorAmountMin);
      return;
    }

    final saved = await ref
        .read(recurringControllerProvider.notifier)
        .updateSeries(
          widget.series,
          amount: amount,
          endDate: _endDate,
          isActive: _isActive,
          frequency: _frequency,
          interval: _interval,
        );
    if (!saved) return;
    toastification.show(
      type: ToastificationType.success,
      style: ToastificationStyle.fillColored,
      title: Text(l10n.recurringSaved),
      autoCloseDuration: const Duration(seconds: 3),
      alignment: Alignment.bottomRight,
    );
    if (mounted) context.pop();
  }

  Future<void> _stop() async {
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: l10n.stopSeries,
        subTitle: l10n.stopSeriesMessage,
        icon: Iconsax.trash,
        actionTitle: l10n.delete,
        onPressed: () => context.pop(true),
      ),
    );
    if (confirm != true) return;
    final deleted = await ref
        .read(recurringControllerProvider.notifier)
        .deleteSeries(widget.series.id);
    if (deleted && mounted) context.pop();
  }

  Future<void> _pickEndDate() async {
    final now = clock.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? widget.series.nextDue,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 30),
    );
    if (picked != null) setState(() => _endDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      recurringControllerProvider,
      (_, next) => next.showToastOnError(context),
    );
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(l10n.editRecurring, style: textTheme.headlineSmall),
        actions: [
          IconButton(
            tooltip: l10n.stopSeries,
            style: IconButton.styleFrom(
              backgroundColor: context.palette.dangerTint,
            ),
            onPressed: _stop,
            icon: Icon(Iconsax.trash, color: context.palette.danger),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l10n.recurringFutureOnly,
            style: textTheme.titleSmall!.copyWith(
              color: context.palette.neutral,
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.amount, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          CurrencyAmountField(
            controller: _amount,
            currency: widget.series.accountCurrency.code,
            onChanged: (_) => setState(() => _amountError = null),
          ),
          if (_amountError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _amountError!,
                style: textTheme.titleSmall!.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text(l10n.frequency, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          AnimatedChoiceChips(
            children: [
              for (final frequency in RecurrenceFrequency.values)
                AnimatedChoiceChip(
                  label: frequency.label(l10n),
                  selected: _frequency == frequency,
                  onTap: () => setState(() => _frequency = frequency),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // "Every 2 months", with - / +.
          Row(
            children: [
              IconButton.outlined(
                tooltip: l10n.repeatMoreOften,
                onPressed: _interval > 1
                    ? () => setState(() => _interval--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Text(
                  _frequency.every(l10n, _interval),
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
              ),
              IconButton.outlined(
                tooltip: l10n.repeatLessOften,
                onPressed: _interval < 99
                    ? () => setState(() => _interval++)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l10n.endDate, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          AnimatedChoiceChips(
            children: [
              AnimatedChoiceChip(
                label: l10n.noEndDate,
                selected: _endDate == null,
                onTap: () => setState(() => _endDate = null),
              ),
              AnimatedChoiceChip(
                icon: Iconsax.calendar_1,
                label: _endDate == null
                    ? l10n.selectDate
                    : l10n.untilDate(DateFormat.yMMMd().format(_endDate!)),
                selected: _endDate != null,
                onTap: _pickEndDate,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.activeSeries),
            value: _isActive,
            onChanged: (value) => setState(() => _isActive = value),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: PrimaryButton(text: l10n.saveChanges, onPressed: _save),
        ),
      ),
    );
  }
}

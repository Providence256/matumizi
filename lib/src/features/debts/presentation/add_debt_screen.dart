import 'package:clock/clock.dart';
import 'package:matumizi/src/utils/async_value_ui.dart';
import 'package:matumizi/src/features/debts/presentation/debt_controller.dart';
import 'package:matumizi/src/common_widgets/animated_choice_chip.dart';
import 'package:matumizi/src/common_widgets/app_bar_title.dart';
import 'package:matumizi/src/common_widgets/primary_button.dart';
import 'package:matumizi/src/common_widgets/segmented_pill.dart';
import 'package:matumizi/src/features/currency/presentation/currency_screen_args.dart';
import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/transaction/presentation/widgets/currency_amount_field.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/routing/app_route.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';

/// Records a new debt ([direction]), or edits [debt].
class AddDebtScreen extends ConsumerStatefulWidget {
  const AddDebtScreen({
    super.key,
    this.debt,
    this.direction = DebtDirection.lent,
  });

  final Debt? debt;
  final DebtDirection direction;

  @override
  ConsumerState<AddDebtScreen> createState() => _AddDebtScreenState();
}

class _AddDebtScreenState extends ConsumerState<AddDebtScreen> {
  late final _person = TextEditingController(text: widget.debt?.person ?? '');
  late final _amount = TextEditingController(
    text: widget.debt?.amount.toStringAsFixed(2) ?? '',
  );
  late final _note = TextEditingController(text: widget.debt?.note ?? '');
  late DebtDirection _direction = widget.debt?.direction ?? widget.direction;
  late Currency _currency =
      widget.debt?.currency ?? ref.read(defaultCurrencyProvider);
  late DateTime _date = widget.debt?.date ?? clock.now();
  late DateTime? _dueDate = widget.debt?.dueDate;
  String? _personError;
  String? _amountError;

  bool get _isEditing => widget.debt != null;

  @override
  void dispose() {
    _person.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final person = _person.text.trim();
    final amount = double.tryParse(_amount.text.replaceAll(',', '.'));
    setState(() {
      _personError = person.isEmpty ? l10n.errorNameRequired : null;
      _amountError = amount == null || amount < 0.01
          ? l10n.errorAmountMin
          : amount > 100000000
          ? l10n.errorAmountMax
          : null;
    });
    if (_personError != null || _amountError != null) return;

    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final saved = await ref
        .read(debtControllerProvider.notifier)
        .saveDebt(
          existing: widget.debt,
          direction: _direction,
          person: person,
          amount: amount!,
          currency: _currency,
          date: _date,
          dueDate: _dueDate,
          note: note,
        );
    if (!saved) return;
    toastification.show(
      type: ToastificationType.success,
      style: ToastificationStyle.fillColored,
      title: Text(l10n.debtSaved),
      autoCloseDuration: const Duration(seconds: 3),
      alignment: Alignment.bottomRight,
    );
    if (mounted) context.pop();
  }

  Future<DateTime?> _pick(DateTime initial, {DateTime? first}) {
    FocusManager.instance.primaryFocus?.unfocus();
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first ?? DateTime(2000),
      lastDate: DateTime(clock.now().year + 50),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      debtControllerProvider,
      (_, next) => next.showToastOnError(context),
    );
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final dateFormat = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          _isEditing ? l10n.editDebt : l10n.newDebt,
          style: textTheme.headlineSmall,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SegmentedPill(
            values: DebtDirection.values,
            selected: _direction,
            label: (d) => d == DebtDirection.lent
                ? l10n.debtDirectionLent
                : l10n.debtDirectionBorrowed,
            onChanged: (d) => setState(() => _direction = d),
          ),
          const SizedBox(height: 20),
          Text(l10n.debtPerson, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _person,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: l10n.debtPersonHint,
              errorText: _personError,
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.amount, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          CurrencyAmountField(
            controller: _amount,
            currency: _currency.code,
            onChanged: (_) {},
            onCurrencyTap: () => context.pushNamed(
              AppRoute.currency.name,
              extra: CurrencyScreenArgs(
                mode: CurrencyScreenMode.debt,
                selectedCurrency: _currency,
                onSelect: (currency) => setState(() => _currency = currency),
              ),
            ),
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
          Text(l10n.date, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AnimatedChoiceChip(
              icon: Iconsax.calendar_1,
              label: dateFormat.format(_date),
              selected: false,
              onTap: () async {
                final picked = await _pick(_date);
                if (picked != null) setState(() => _date = picked);
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.debtDueDate, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          AnimatedChoiceChips(
            children: [
              AnimatedChoiceChip(
                label: l10n.noDeadline,
                selected: _dueDate == null,
                onTap: () => setState(() => _dueDate = null),
              ),
              AnimatedChoiceChip(
                icon: Iconsax.calendar_1,
                label: _dueDate == null
                    ? l10n.selectDate
                    : dateFormat.format(_dueDate!),
                selected: _dueDate != null,
                onTap: () async {
                  final picked = await _pick(
                    _dueDate ?? _date.add(const Duration(days: 30)),
                    first: _date,
                  );
                  if (picked != null) setState(() => _dueDate = picked);
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l10n.commentOptional, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            maxLines: 2,
            decoration: InputDecoration(hintText: l10n.addNoteHint),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.debtVirtualHint,
            style: textTheme.titleSmall!.copyWith(
              color: context.palette.neutral,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: PrimaryButton(
            text: _isEditing ? l10n.saveChanges : l10n.newDebt,
            onPressed: _save,
          ),
        ),
      ),
    );
  }
}

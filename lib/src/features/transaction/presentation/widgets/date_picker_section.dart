import 'package:clock/clock.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:matumizi/src/common_widgets/picker_field.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class DatePickerSection extends StatelessWidget {
  const DatePickerSection({
    super.key,
    this.selectedDate,
    required this.onDateSelected,
  });

  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateSelected;

  Future<void> _selectDateDialog(BuildContext context) async {
    final config = CalendarDatePicker2WithActionButtonsConfig(
      lastDate: clock.now(),
      calendarType: CalendarDatePicker2Type.single,
      selectedDayHighlightColor: context.palette.accent,
      dayTextStyle: context.textStyles.calendarDay,
      weekdayLabelTextStyle: context.textStyles.calendarWeekday,
    );

    final results = await showCalendarDatePicker2Dialog(
      context: context,
      config: config,
      value: selectedDate == null ? const [] : [selectedDate!],
      dialogSize: const Size(325, 400),
      // The package's own dialog: the corners and colour of the others.
      borderRadius: BorderRadius.circular(context.shapes.card),
      dialogBackgroundColor: DialogTheme.of(context).backgroundColor,
    );

    if (results != null && results.isNotEmpty) {
      onDateSelected(results.first);
    }
  }

  /// "Aujourd'hui" / "Hier" under the date, when it is one of those.
  static String? _relative(DateTime date, AppLocalizations l10n) {
    final now = clock.now();
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(date.year, date.month, date.day)).inDays;
    return switch (days) {
      0 => l10n.today,
      1 => l10n.yesterday,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = selectedDate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(l10n.date, style: Theme.of(context).textTheme.titleMedium),
        PickerField(
          color: Theme.of(context).colorScheme.primary,
          leading: const Icon(Iconsax.calendar_1),
          // "mer. 2 déc. 2026", in the user's language.
          value: date == null ? null : DateFormat.yMMMEd().format(date),
          subtitle: date == null ? null : _relative(date, l10n),
          placeholder: l10n.selectDate,
          onTap: () => _selectDateDialog(context),
        ),
      ],
    );
  }
}

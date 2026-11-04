import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class DatePickerSection extends StatelessWidget {
  const DatePickerSection({
    super.key,
    this.selectedDate,
    required this.onDateSelected,
  });

  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateSelected;

  Future<void> _selectDateDialog(BuildContext context) async {
    var config = CalendarDatePicker2WithActionButtonsConfig(
      lastDate: DateTime.now(),
      calendarType: CalendarDatePicker2Type.single,
      selectedDayHighlightColor: AppColors.secondaryColor,
      dayTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      weekdayLabelTextStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.primaryColor,
        letterSpacing: 0.5,
      ),
    );

    final results = await showCalendarDatePicker2Dialog(
      context: context,
      config: config,
      value: selectedDate == null ? const [] : [selectedDate!],
      dialogSize: Size(325, 400),
    );

    if (results != null && results.isNotEmpty) {
      onDateSelected(results.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(context.l10n.date, style: Theme.of(context).textTheme.titleMedium),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            // Otherwise the amount field gets the focus back on close and
            // its keyboard hides the Save button.
            FocusManager.instance.primaryFocus?.unfocus();
            _selectDateDialog(context);
          },
          child: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).dividerColor),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              spacing: 20,
              children: [
                Icon(
                  Iconsax.calendar_1,
                  color: Theme.of(context).colorScheme.primary,
                ),
                Text(
                  selectedDate != null
                      ? _formateDate(selectedDate!)
                      : context.l10n.selectDate,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formateDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:expense_tracker/constants/app_colors.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimeCard extends StatelessWidget {
  const DateTimeCard({
    super.key,
    this.dateLabel,
    this.timeLabel,
    required this.onDateTap,
    required this.onTimeTap,
  });

  final DateTime? dateLabel;
  final TimeOfDay? timeLabel;

  final ValueChanged<DateTime?> onDateTap;
  final ValueChanged<TimeOfDay?> onTimeTap;

  Future<void> _pickDate(BuildContext context) async {
    final results = await showCalendarDatePicker2Dialog(
      context: context,
      config: CalendarDatePicker2WithActionButtonsConfig(
        firstDate: DateTime.now(),
        calendarType: CalendarDatePicker2Type.single,
        selectedDayHighlightColor: AppColors.secondaryColor,
        dayTextStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        weekdayLabelTextStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryColor,
          letterSpacing: 0.5,
        ),
        controlsTextStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      dialogSize: const Size(325, 400),
    );
    if (results != null && results.isNotEmpty && results.first != null) {
      onDateTap(results.first);
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: timeLabel ?? TimeOfDay.now(),
      initialEntryMode: TimePickerEntryMode.inputOnly,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.secondaryColor,
          ),
          timePickerTheme: TimePickerThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      onTimeTap(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 0.5,
        ),
      ),
      child: Column(
        children: [
          DateTimeRow(
            icon: Icons.calendar_month_rounded,
            iconBg: const Color(0xFFEEF3FF),
            iconColor: const Color(0xFF3B6EE0),
            sublabel: context.l10n.date,
            value: _formattedDate(context),
            hasValue: dateLabel != null,
            onTap: () => _pickDate(context),
            showDivider: true,
          ),
          DateTimeRow(
            icon: Icons.access_time_rounded,
            iconBg: const Color(0xFFF0FAF4),
            iconColor: const Color(0xFF1D9E75),
            sublabel: context.l10n.time,
            value: _formattedTime(context),
            hasValue: timeLabel != null,
            onTap: () => _pickTime(context),
            showDivider: false,
          ),
        ],
      ),
    );
  }

  String _formattedDate(BuildContext context) {
    if (dateLabel == null) return context.l10n.selectADate;
    return DateFormat.yMMMd().format(dateLabel!);
  }

  /// "8:30 PM" or "20:30", following the language and the device setting.
  String _formattedTime(BuildContext context) {
    if (timeLabel == null) return context.l10n.selectATime;
    return timeLabel!.format(context);
  }
}

class DateTimeRow extends StatelessWidget {
  const DateTimeRow({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.sublabel,
    required this.value,
    required this.hasValue,
    required this.showDivider,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg, iconColor;
  final String sublabel, value;
  final bool hasValue, showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.vertical(
            top: showDivider ? const Radius.circular(16) : Radius.zero,
            bottom: !showDivider ? const Radius.circular(16) : Radius.zero,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sublabel,
                        style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: hasValue
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: hasValue
                              ? Theme.of(context).colorScheme.onSurface
                              : Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Theme.of(context).colorScheme.outline,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 0.5,
            thickness: 0.5,
            color: Theme.of(context).colorScheme.outline,
          ),
      ],
    );
  }
}

import 'package:matumizi/src/common_widgets/outlined_surface.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:matumizi/src/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';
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
        // One "December 2026" button that can shrink. The separate month
        // and year buttons can't, and overflowed the dialog's width.
        disableMonthPicker: true,
        selectedDayHighlightColor: context.palette.accent,
        dayTextStyle: context.textStyles.calendarDay.copyWith(
          fontWeight: FontWeight.w500,
        ),
        weekdayLabelTextStyle: context.textStyles.calendarWeekday,
        controlsTextStyle: context.textStyles.calendarControls,
      ),
      // The reminder's date, or today: shown selected, so OK alone picks
      // it (an empty selection made OK do nothing).
      value: [dateLabel ?? DateTime.now()],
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
          // The app's scheme (light or dark), the accent in orange.
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(primary: context.palette.accent),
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
    final palette = context.palette;
    // Soft tints of each colour, darker in dark mode (pastel squares
    // glared there).
    Color tint(Color color) => palette.tint(color, Tint.soft);

    return OutlinedSurface(
      color: context.palette.card,
      radius: 20,
      side: BorderSide(color: context.palette.cardBorder),
      child: Column(
        children: [
          DateTimeRow(
            icon: Icons.calendar_month_rounded,
            iconBg: tint(palette.dateAccent),
            iconColor: palette.dateIcon,
            sublabel: context.l10n.date,
            value: _formattedDate(context),
            hasValue: dateLabel != null,
            onTap: () => _pickDate(context),
            showDivider: true,
          ),
          DateTimeRow(
            icon: Icons.access_time_rounded,
            iconBg: tint(palette.timeAccent),
            iconColor: palette.timeIcon,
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
        // Its ink is clipped by the card's corners.
        InkWell(
          onTap: onTap,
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
                      Text(sublabel, style: context.textStyles.fieldSublabel),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: context.textStyles.fieldValue.copyWith(
                          fontWeight: hasValue
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: hasValue
                              ? Theme.of(context).colorScheme.onSurface
                              : context.palette.textPlaceholder,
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

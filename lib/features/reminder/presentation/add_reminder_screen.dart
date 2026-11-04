import 'package:expense_tracker/common/widgets/app_bar_title.dart';
import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:expense_tracker/features/reminder/domain/reminder_save_provider.dart';
import 'package:expense_tracker/features/reminder/presentation/reminder_form_controller.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/date_time_card.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/reminder_frequency_chips.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/section_label.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/styled_textfield.dart';
import 'package:expense_tracker/l10n/error_messages.dart';
import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

class AddReminderScreen extends ConsumerStatefulWidget {
  const AddReminderScreen({super.key, this.reminder});
  final Reminder? reminder;
  @override
  ConsumerState<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends ConsumerState<AddReminderScreen> {
  final _titleController = TextEditingController();
  final _commentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool get _isEditing => widget.reminder != null;
  ReminderFormController get _formNotifier =>
      ref.read(reminderFormProvider(widget.reminder).notifier);

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final reminder = widget.reminder!;
      _titleController.text = reminder.name;
      _commentController.text = reminder.comment;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formData = ref.watch(reminderFormProvider(widget.reminder));

    ref.listen(reminderSaveProvider, (prev, next) {
      next.when(
        data: (_) {
          toastification.show(
            type: ToastificationType.success,
            style: ToastificationStyle.fillColored,
            title: Text(
              _isEditing
                  ? context.l10n.reminderUpdated
                  : context.l10n.reminderAdded,
            ),
            autoCloseDuration: Duration(seconds: 5),
            alignment: Alignment.bottomRight,
          );
          _formNotifier.reset();
          context.pop();
        },
        error: (error, _) {
          toastification.show(
            type: ToastificationType.error,
            style: ToastificationStyle.fillColored,
            title: Text(errorMessage(error, context.l10n)),
            autoCloseDuration: Duration(seconds: 3),
            alignment: Alignment.bottomRight,
          );
        },
        loading: () {},
      );
    });

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: AppBarTitle(
          _isEditing ? context.l10n.editReminder : context.l10n.newReminder,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  ref
                      .read(reminderSaveProvider.notifier)
                      .addOrEditReminder(formData);
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Theme.of(context).colorScheme.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                context.l10n.save,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              SectionLabel(text: context.l10n.reminderName),
              const SizedBox(height: 8),
              StyledTextField(
                controller: _titleController,
                hint: context.l10n.reminderNameHint,
                onChanged: (value) => _formNotifier.updateName(value),
              ),
              const SizedBox(height: 10),
              //Reminder frequency
              SectionLabel(text: context.l10n.reminderFrequency),
              const SizedBox(height: 8),
              ReminderFrequencyChips(
                selectedOption: formData.option,
                onChanged: (value) =>
                    _formNotifier.updateFrequencyOption(value),
              ),
              const SizedBox(height: 10),
              // Date
              SectionLabel(text: context.l10n.dateAndTime),
              const SizedBox(height: 8),
              DateTimeCard(
                dateLabel: formData.date,
                timeLabel: formData.time,
                onDateTap: (date) => _formNotifier.updateDate(date!),
                onTimeTap: (time) => _formNotifier.updateTime(time!),
              ),
              const SizedBox(height: 10),
              // Description
              SectionLabel(text: context.l10n.comment),
              StyledTextField(
                controller: _commentController,
                hint: context.l10n.addNoteHint,
                maxLines: 2,
                onChanged: (value) => _formNotifier.updateComment(value),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

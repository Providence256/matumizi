import 'package:expense_tracker/l10n/l10n.dart';
import 'package:flutter/material.dart';

class CommentSection extends StatelessWidget {
  const CommentSection({
    super.key,
    required this.controller,
    required this.onChanged,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          context.l10n.commentOptional,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        TextFormField(
          controller: controller,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: Colors.grey.shade600,
          ),
          decoration: InputDecoration(
            hintText: context.l10n.addNoteHint,
            hintStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Colors.grey.shade600,
            ),
          ),
          maxLines: 3,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

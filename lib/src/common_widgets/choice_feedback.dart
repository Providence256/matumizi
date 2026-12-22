import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:matumizi/src/common_widgets/animations.dart';

/// How long a picker stays open after a choice, so the new selection is
/// seen before the sheet goes.
const choiceConfirmDelay = Duration(milliseconds: 180);

/// Feedback for a choice that closes its picker: a light tick felt in the
/// hand, then a short pause (none when the system asks for fewer
/// animations). Await it before closing.
Future<void> confirmChoice(BuildContext context) async {
  unawaited(HapticFeedback.selectionClick());
  if (!reduceMotion(context)) await Future<void>.delayed(choiceConfirmDelay);
}

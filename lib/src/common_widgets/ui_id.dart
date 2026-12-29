import 'package:flutter/widgets.dart';

/// Gives [child] its own semantics node carrying [id] (see `UiIds`), so a
/// UI test can tap it without depending on the language.
class UiId extends StatelessWidget {
  const UiId(this.id, {super.key, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(identifier: id, container: true, child: child);
  }
}

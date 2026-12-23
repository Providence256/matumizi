import 'package:flutter/widgets.dart';

extension LargeText on BuildContext {
  /// The phone's text size is at least 150 %: side-by-side boxes become a
  /// column, their words would no longer fit next to each other.
  bool get hasLargeText => MediaQuery.textScalerOf(this).scale(10) >= 15;
}

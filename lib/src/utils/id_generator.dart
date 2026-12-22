import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Makes the id of a new record (account, transaction, transfer…).
/// Overridden in tests for predictable ids.
final idGeneratorProvider = Provider<String Function()>(
  (ref) =>
      () => const Uuid().v1(),
);

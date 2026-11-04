import 'package:flutter_riverpod/flutter_riverpod.dart';

final formatDateProvider = Provider.family<String, DateTime>((ref, date) {
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
});

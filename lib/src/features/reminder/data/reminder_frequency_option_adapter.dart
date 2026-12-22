import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:hive_flutter/adapters.dart';

class ReminderFrequencyOptionAdapter extends TypeAdapter<FrequencyOptions> {
  @override
  FrequencyOptions read(BinaryReader reader) {
    return FrequencyOptions.values.byName(reader.readString());
  }

  @override
  int get typeId => 111;

  @override
  void write(BinaryWriter writer, FrequencyOptions obj) {
    writer.writeString(obj.name);
  }
}

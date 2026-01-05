import 'package:hive/hive.dart';

import '../domain/mood_entry.dart';
import '../domain/mood_type.dart';

class MoodEntryAdapter extends TypeAdapter<MoodEntry> {
  @override
  final int typeId = 2;

  @override
  MoodEntry read(BinaryReader reader) {
    return MoodEntry(
      timestamp: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      mood: reader.read() as MoodType,
    );
  }

  @override
  void write(BinaryWriter writer, MoodEntry obj) {
    writer.writeInt(obj.timestamp.millisecondsSinceEpoch);
    writer.write(obj.mood);
  }
}

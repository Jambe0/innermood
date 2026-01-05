import 'package:hive/hive.dart';

import '../domain/mood_type.dart';

class MoodTypeAdapter extends TypeAdapter<MoodType> {
  @override
  final int typeId = 1;

  @override
  MoodType read(BinaryReader reader) {
    return MoodType.values[reader.readInt()];
  }

  @override
  void write(BinaryWriter writer, MoodType obj) {
    writer.writeInt(obj.index);
  }
}

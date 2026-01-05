import 'package:hive/hive.dart';

import '../domain/mood_type.dart';

class LastMoodStorage {
  static const _key = 'last_mood';

  static MoodType? get() {
    final box = Hive.box('app');
    final index = box.get(_key);

    return index == null ? null : MoodType.values[index];
  }

  static Future<void> save(MoodType mood) async {
    final box = Hive.box('app');
    await box.put(_key, mood.index);
  }
}

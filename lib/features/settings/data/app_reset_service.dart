import 'package:hive/hive.dart';

import 'package:innermood/features/habit/domain/habit.dart';
import 'package:innermood/features/mood/domain/mood_entry.dart';

class AppResetService {
  Future<void> resetAll() async {
    final moodBox = Hive.box<MoodEntry>('moods');
    final habitBox = Hive.box<Habit>('habits');

    await moodBox.clear();
    await habitBox.clear();
  }
}

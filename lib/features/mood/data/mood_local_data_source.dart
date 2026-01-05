import 'package:hive/hive.dart';

import 'package:innermood/shared/extensions/date_only.dart';

import '../domain/mood_entry.dart';
import '../domain/mood_day_group.dart';

class MoodLocalDataSource {
  final Box<MoodEntry> box = Hive.box<MoodEntry>('moods');

  void addMood(MoodEntry entry) {
    box.add(entry);
  }

  List<MoodEntry> getAll() {
    return box.values.toList();
  }

  List<MoodDayGroup> groupByDay() {
    final Map<DateTime, List<MoodEntry>> map = {};

    for (final entry in box.values) {
      final day = entry.timestamp.dateOnly;
      map.putIfAbsent(day, () => []).add(entry);
    }

    return map.entries
        .map((e) => MoodDayGroup(day: e.key, entries: e.value))
        .toList();
  }
}

import 'mood_entry.dart';
import 'mood_type.dart';

class MoodDayGroup {
  final DateTime day;
  final List<MoodEntry> entries;

  MoodDayGroup({required this.day, required this.entries});

  MoodType get dominantMood {
    final Map<MoodType, int> counter = {};

    for (final entry in entries) {
      counter[entry.mood] = (counter[entry.mood] ?? 0) + 1;
    }

    int maxCount = 0;
    MoodType? result;

    for (final entry in entries.reversed) {
      final count = counter[entry.mood]!;

      if (count >= maxCount) {
        maxCount = count;
        result = entry.mood;
      }
    }

    return result!;
  }
}

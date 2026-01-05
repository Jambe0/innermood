import '../../habit/domain/habit_completion.dart';
import '../../mood/domain/mood_entry.dart';

class HabitMoodCorrelationResult {
  final String habitId;
  final double delta;

  HabitMoodCorrelationResult({required this.habitId, required this.delta});
}

List<HabitMoodCorrelationResult> calculateHabitMoodCorrelation({
  required List<HabitCompletion> completions,
  required List<MoodEntry> moods,
  Duration window = const Duration(hours: 4),
}) {
  final Map<String, List<double>> deltas = {};

  for (final completion in completions) {
    final before = moods
        .where(
          (m) =>
              m.timestamp.isBefore(completion.completedAt) &&
              completion.completedAt.difference(m.timestamp) <= window,
        )
        .toList();

    final after = moods
        .where(
          (m) =>
              m.timestamp.isAfter(completion.completedAt) &&
              m.timestamp.difference(completion.completedAt) <= window,
        )
        .toList();

    if (before.isEmpty || after.isEmpty) continue;

    final avgBefore =
        before.map((m) => m.score).reduce((a, b) => a + b) / before.length;

    final avgAfter =
        after.map((m) => m.score).reduce((a, b) => a + b) / after.length;

    final delta = avgAfter - avgBefore;

    deltas.putIfAbsent(completion.habitId, () => []).add(delta);
  }

  return deltas.entries.map((entry) {
    final avgDelta = entry.value.reduce((a, b) => a + b) / entry.value.length;

    return HabitMoodCorrelationResult(habitId: entry.key, delta: avgDelta);
  }).toList();
}

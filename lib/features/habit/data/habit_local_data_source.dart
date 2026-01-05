import 'package:hive/hive.dart';

import '../domain/habit.dart';
import '../domain/habit_completion.dart';

class HabitLocalDataSource {
  // Storage
  final Box<Habit> habitBox = Hive.box<Habit>('habits');
  final Box<HabitCompletion> completionBox = Hive.box<HabitCompletion>(
    'habit_completions',
  );

  // Queries
  List<Habit> getHabits() {
    return habitBox.values.toList();
  }

  List<HabitCompletion> getAllCompletions() {
    return completionBox.values.toList();
  }

  List<HabitCompletion> getCompletionsForHabit(String habitId) {
    return completionBox.values
        .where((completion) => completion.habitId == habitId)
        .toList();
  }
}

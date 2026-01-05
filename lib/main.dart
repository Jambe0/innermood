import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'features/habit/domain/habit.dart';
import 'features/habit/domain/habit_completion.dart';
import 'features/mood/data/mood_entry_adapter.dart';
import 'features/mood/data/mood_type_adapter.dart';
import 'features/mood/domain/mood_entry.dart';
import 'features/mood/presentation/mood_theme_scope.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  await Hive.openBox('app');

  Hive.registerAdapter(MoodTypeAdapter());
  Hive.registerAdapter(MoodEntryAdapter());
  await Hive.openBox<MoodEntry>('moods');

  Hive.registerAdapter(HabitAdapter());
  Hive.registerAdapter(HabitCompletionAdapter());
  Hive.registerAdapter(HabitCategoryAdapter());
  await Hive.openBox<Habit>('habits');
  await Hive.openBox<HabitCompletion>('habit_completions');

  runApp(MoodThemeScope(child: const InnerMoodApp()));
}

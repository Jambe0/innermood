import 'package:hive/hive.dart';

part 'habit_completion.g.dart';

@HiveType(typeId: 5)
class HabitCompletion extends HiveObject {
  @HiveField(0)
  final String habitId;

  @HiveField(1)
  final DateTime completedAt;

  HabitCompletion({required this.habitId, required this.completedAt});
}

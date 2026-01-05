import 'package:hive/hive.dart';

part 'habit.g.dart';

@HiveType(typeId: 3)
class Habit extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  final String? note;

  @HiveField(3)
  HabitCategory category;

  @HiveField(4)
  final DateTime createdAt;

  Habit({
    required this.id,
    required this.title,
    required this.category,
    required this.createdAt,
    this.note,
  });
}

@HiveType(typeId: 4)
enum HabitCategory {
  @HiveField(0)
  physical,

  @HiveField(1)
  mental,

  @HiveField(2)
  routine,

  @HiveField(3)
  social,
}

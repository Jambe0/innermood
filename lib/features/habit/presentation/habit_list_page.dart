import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../domain/habit.dart';
import '../domain/habit_completion.dart';
import 'habit_form_page.dart';

// Helpers
bool isCompletedToday(String habitId, Box<HabitCompletion> box) {
  final now = DateTime.now();

  return box.values.any(
    (completion) =>
        completion.habitId == habitId &&
        completion.completedAt.year == now.year &&
        completion.completedAt.month == now.month &&
        completion.completedAt.day == now.day,
  );
}

class HabitListPage extends StatelessWidget {
  const HabitListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final habitBox = Hive.box<Habit>('habits');
    final completionBox = Hive.box<HabitCompletion>('habit_completions');

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          habitBox.listenable(),
          completionBox.listenable(),
        ]),
        builder: (context, _) {
          if (habitBox.isEmpty) {
            return const _EmptyHabitState();
          }

          final habits = habitBox.values.toList();

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: habits.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final habit = habits[index];
              final completedToday = isCompletedToday(habit.id, completionBox);

              return _HabitCard(
                habit: habit,
                completedToday: completedToday,
                onComplete: () {
                  if (completedToday) return;

                  completionBox.add(
                    HabitCompletion(
                      habitId: habit.id,
                      completedAt: DateTime.now(),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: _AddHabitButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HabitFormPage()),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class _AddHabitButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _AddHabitButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.add, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Add habit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHabitState extends StatelessWidget {
  const _EmptyHabitState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.self_improvement, size: 48, color: Colors.black38),
            SizedBox(height: 16),
            Text(
              'No habits yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              'Start with one small habit that matters to you.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  final Habit habit;
  final bool completedToday;
  final VoidCallback onComplete;

  const _HabitCard({
    required this.habit,
    required this.completedToday,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onComplete,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: completedToday
              ? Colors.green.withValues(alpha: 0.08)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: completedToday
                ? Colors.green.withValues(alpha: 0.4)
                : Colors.black.withValues(alpha: 0.05),
          ),
        ),
        child: Row(
          children: [
            _CategoryIcon(habit.category),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                habit.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  decoration: completedToday
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
            Icon(
              completedToday
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: completedToday ? Colors.green : Colors.black26,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  final HabitCategory category;

  const _CategoryIcon(this.category);

  @override
  Widget build(BuildContext context) {
    late final IconData icon;
    late final Color color;

    switch (category) {
      case HabitCategory.physical:
        icon = Icons.directions_run;
        color = Colors.green;
        break;
      case HabitCategory.mental:
        icon = Icons.psychology;
        color = Colors.blue;
        break;
      case HabitCategory.routine:
        icon = Icons.event_repeat;
        color = Colors.orange;
        break;
      case HabitCategory.social:
        icon = Icons.people;
        color = Colors.purple;
        break;
    }

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}

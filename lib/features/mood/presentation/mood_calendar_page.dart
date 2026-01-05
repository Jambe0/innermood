import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../domain/mood_entry.dart';
import '../domain/mood_type.dart';
import 'mood_history_page.dart';
import 'mood_theme.dart';

class MoodCalendarPage extends StatefulWidget {
  const MoodCalendarPage({super.key});

  @override
  State<MoodCalendarPage> createState() => _MoodCalendarPageState();
}

class _MoodCalendarPageState extends State<MoodCalendarPage> {
  DateTime _focusedMonth = DateTime.now();

  void _nextMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
    });
  }

  void _prevMonth() {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isLandscape = media.orientation == Orientation.landscape;
    final maxCalendarWidth = isLandscape ? media.size.width : 420.0;

    final moodBox = Hive.box<MoodEntry>('moods');

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: moodBox.listenable(),
          builder: (context, Box<MoodEntry> box, _) {
            final moods = box.values.toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.yMMMM().format(_focusedMonth),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'A gentle overview of your emotions',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.center,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxCalendarWidth),
                      child: GestureDetector(
                        onHorizontalDragEnd: (details) {
                          final v = details.primaryVelocity;
                          if (v == null) return;
                          if (v < 0) _nextMonth();
                          if (v > 0) _prevMonth();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.06),
                            ),
                          ),
                          child: Column(
                            children: [
                              const _WeekdayHeader(),
                              const SizedBox(height: 12),
                              _ResponsiveCalendarGrid(
                                month: _focusedMonth,
                                moods: moods,
                                onDayTap: (date) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => MoodHistoryPage(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Tap a day to revisit how you felt.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader();

  @override
  Widget build(BuildContext context) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Row(
      children: days
          .map(
            (d) => Expanded(
              child: Center(
                child: Text(
                  d,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ResponsiveCalendarGrid extends StatelessWidget {
  final DateTime month;
  final List<MoodEntry> moods;
  final ValueChanged<DateTime> onDayTap;

  const _ResponsiveCalendarGrid({
    required this.month,
    required this.moods,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape =
            MediaQuery.of(context).orientation == Orientation.landscape;

        final emojiSize = isLandscape ? 30.0 : 11.0;

        const columns = 7;
        const spacing = 8.0;

        final cellSize =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;

        final gridHeight = (cellSize * 6) + (spacing * 5);

        final firstDay = DateTime(month.year, month.month, 1);
        final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
        final startOffset = firstDay.weekday - 1;
        final totalCells = startOffset + daysInMonth;

        return SizedBox(
          height: gridHeight,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
            ),
            itemCount: totalCells,
            itemBuilder: (context, index) {
              if (index < startOffset) {
                return const SizedBox();
              }

              final day = index - startOffset + 1;
              final date = DateTime(month.year, month.month, day);
              final mood = _dominantMoodForDay(date);
              final isToday = _isToday(date);

              return Center(
                child: SizedBox(
                  width: cellSize,
                  height: cellSize,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: mood == null ? null : () => onDayTap(date),
                          child: Container(
                            width: cellSize,
                            height: cellSize,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: mood == null
                                  ? Colors.transparent
                                  : MoodTheme.backgroundColor(
                                      mood,
                                    ).withValues(alpha: 0.55),
                              border: isToday
                                  ? Border.all(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            child: Text(
                              day.toString(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: mood == null
                                    ? Colors.black45
                                    : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (mood != null)
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Text(
                            _emoji(mood),
                            style: TextStyle(fontSize: emojiSize),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  MoodType? _dominantMoodForDay(DateTime date) {
    final sameDay = moods.where(
      (m) =>
          m.timestamp.year == date.year &&
          m.timestamp.month == date.month &&
          m.timestamp.day == date.day,
    );

    if (sameDay.isEmpty) return null;

    final Map<MoodType, int> counter = {};

    for (final m in sameDay) {
      counter[m.mood] = (counter[m.mood] ?? 0) + 1;
    }

    MoodType? result;
    int max = 0;

    for (final m in sameDay) {
      final count = counter[m.mood]!;
      if (count >= max) {
        max = count;
        result = m.mood;
      }
    }

    return result;
  }

  String _emoji(MoodType mood) {
    switch (mood) {
      case MoodType.depressed:
        return '😞';
      case MoodType.anxious:
        return '😟';
      case MoodType.sad:
        return '😔';
      case MoodType.apathetic:
        return '😐';
      case MoodType.neutral:
        return '😌';
      case MoodType.calm:
        return '🙂';
      case MoodType.happy:
        return '😊';
      case MoodType.energetic:
        return '😄';
      case MoodType.excited:
        return '🤩';
    }
  }
}

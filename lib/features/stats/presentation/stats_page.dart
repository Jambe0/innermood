import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../habit/domain/habit.dart';
import '../../habit/domain/habit_completion.dart';
import '../../mood/domain/mood_entry.dart';
import '../../mood/domain/mood_type.dart';
import '../../mood/presentation/mood_theme.dart';
import '../domain/habit_mood_correlation.dart';

Map<DateTime, List<MoodEntry>> groupByDay(List<MoodEntry> moods) {
  final map = <DateTime, List<MoodEntry>>{};

  for (final mood in moods) {
    final day = DateTime(
      mood.timestamp.year,
      mood.timestamp.month,
      mood.timestamp.day,
    );
    map.putIfAbsent(day, () => []).add(mood);
  }

  return map;
}

String weekdayName(DateTime date) {
  const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  return days[date.weekday - 1];
}

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          Hive.box<MoodEntry>('moods').listenable(),
          Hive.box<Habit>('habits').listenable(),
          Hive.box<HabitCompletion>('habit_completions').listenable(),
        ]),
        builder: (context, _) {
          final moods = Hive.box<MoodEntry>('moods').values.toList();

          if (moods.length < 2) {
            return const _EmptyState();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _QuickInsights(moods: moods),
                const SizedBox(height: 28),
                _SoftSection(
                  title: 'Mood flow (last 7 days)',
                  child: _MoodTrendChart(moods: moods),
                ),
                const SizedBox(height: 28),
                _SoftSection(
                  title: 'Mood balance',
                  child: _MoodDistribution(moods: moods),
                ),
                const SizedBox(height: 28),
                _SoftSection(
                  title: 'Habits & mood',
                  child: _HabitMoodInsight(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickInsights extends StatelessWidget {
  final List<MoodEntry> moods;

  const _QuickInsights({required this.moods});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _InsightTile(
            label: 'Today',
            value: _todayFeeling(),
            icon: Icons.self_improvement,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InsightTile(
            label: 'This week',
            value: _weekTrend(),
            icon: Icons.timeline,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InsightTile(
            label: 'Best day',
            value: _bestDay(),
            icon: Icons.star_outline,
          ),
        ),
      ],
    );
  }

  String _todayFeeling() {
    final now = DateTime.now();

    final today = moods
        .where(
          (m) =>
              m.timestamp.year == now.year &&
              m.timestamp.month == now.month &&
              m.timestamp.day == now.day,
        )
        .toList();

    if (today.isEmpty) return 'No entries';
    if (today.length < 2) return 'Feeling steady';

    final diff = today.last.score - today.first.score;

    if (diff > 0.8) return 'Feeling lighter';
    if (diff < -0.8) return 'Feeling heavier';
    return 'Feeling steady';
  }

  String _weekTrend() {
    if (moods.length < 4) return 'Still forming';

    final sorted = [...moods]
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final diff = sorted.last.score - sorted.first.score;

    if (diff > 1) return 'Gently improving';
    if (diff < -1) return 'A bit heavier';
    return 'Quite stable';
  }

  String _bestDay() {
    final grouped = groupByDay(moods);
    if (grouped.isEmpty) return '-';

    DateTime best = grouped.keys.first;
    double bestAvg = 0;

    grouped.forEach((day, entries) {
      final avg =
          entries.map((e) => e.score).reduce((a, b) => a + b) / entries.length;

      if (avg > bestAvg) {
        bestAvg = avg;
        best = day;
      }
    });

    return weekdayName(best);
  }
}

class _InsightTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InsightTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.black45),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black45),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _SoftSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Text('🌱', style: TextStyle(fontSize: 42)),
          SizedBox(height: 12),
          Text(
            'Your patterns will appear here.\nTake your time.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _HabitMoodInsight extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final habitBox = Hive.box<Habit>('habits');
    final completionBox = Hive.box<HabitCompletion>('habit_completions');
    final moodBox = Hive.box<MoodEntry>('moods');

    return AnimatedBuilder(
      animation: Listenable.merge([
        habitBox.listenable(),
        completionBox.listenable(),
        moodBox.listenable(),
      ]),
      builder: (context, _) {
        final results = calculateHabitMoodCorrelation(
          completions: completionBox.values.toList(),
          moods: moodBox.values.toList(),
        );

        if (results.isEmpty) {
          return const Text(
            'Patterns will appear as habits and moods accumulate.',
            style: TextStyle(color: Colors.black54),
          );
        }

        return Column(
          children: results.map((result) {
            final habit = habitBox.values.firstWhere(
              (h) => h.id == result.habitId,
            );

            final delta = result.delta;

            late final String text;
            late final Color background;

            if (delta > 0.6) {
              background = Colors.green.withValues(alpha: 0.08);
              text =
                  'You often feel a little lighter on days when you do “${habit.title}”.';
            } else if (delta < -0.6) {
              background = Colors.orange.withValues(alpha: 0.08);
              text =
                  '“${habit.title}” often shows up on days that already feel more demanding.';
            } else {
              background = Colors.blue.withValues(alpha: 0.06);
              text =
                  '“${habit.title}” usually fits into days with a steady mood.';
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(text, style: const TextStyle(fontSize: 14)),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _MoodTrendChart extends StatelessWidget {
  final List<MoodEntry> moods;

  const _MoodTrendChart({required this.moods});

  @override
  Widget build(BuildContext context) {
    final recent =
        moods
            .where(
              (m) => m.timestamp.isAfter(
                DateTime.now().subtract(const Duration(days: 7)),
              ),
            )
            .toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    if (recent.length < 2) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'Not enough data yet',
            style: TextStyle(color: Colors.black45),
          ),
        ),
      );
    }

    final spots = <FlSpot>[
      for (int i = 0; i < recent.length; i++)
        FlSpot(i.toDouble(), recent[i].score.toDouble()),
    ];

    return SizedBox(
      height: 180,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: LineChart(
          LineChartData(
            minY: 1,
            maxY: 9,
            gridData: FlGridData(show: false),
            titlesData: FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            lineTouchData: LineTouchData(
              enabled: true,
              handleBuiltInTouches: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    return LineTooltipItem(
                      spot.y.toInt().toString(),
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                barWidth: 3,
                color: Theme.of(context).colorScheme.primary,
                dotData: FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.18),
                      Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.02),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodDistribution extends StatelessWidget {
  final List<MoodEntry> moods;

  const _MoodDistribution({required this.moods});

  @override
  Widget build(BuildContext context) {
    final Map<MoodType, int> counter = {};

    for (final mood in moods) {
      counter[mood.mood] = (counter[mood.mood] ?? 0) + 1;
    }

    final maxCount = counter.values.reduce((a, b) => a > b ? a : b);

    return Column(
      children: counter.entries.map((entry) {
        final ratio = entry.value / maxCount;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Text(
                entry.key.name[0].toUpperCase() + entry.key.name.substring(1),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    backgroundColor: MoodTheme.backgroundColor(entry.key),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      MoodTheme.cardColor(entry.key),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

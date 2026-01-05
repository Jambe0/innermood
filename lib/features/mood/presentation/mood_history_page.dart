import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/mood_local_data_source.dart';
import '../domain/mood_entry.dart';
import '../domain/mood_type.dart';
import 'mood_theme.dart';

class MoodHistoryPage extends StatelessWidget {
  MoodHistoryPage({super.key});

  final MoodLocalDataSource _dataSource = MoodLocalDataSource();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mood history')),
      body: ValueListenableBuilder(
        valueListenable: _dataSource.box.listenable(),
        builder: (context, _, _) {
          final moods = _dataSource.getAll().reversed.toList();

          if (moods.isEmpty) {
            return const _EmptyHistory();
          }

          final grouped = _groupByDay(moods);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: grouped.entries
                .map(
                  (entry) => _DaySection(date: entry.key, moods: entry.value),
                )
                .toList(),
          );
        },
      ),
    );
  }

  Map<DateTime, List<MoodEntry>> _groupByDay(List<MoodEntry> moods) {
    final Map<DateTime, List<MoodEntry>> map = {};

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
}

class _DaySection extends StatelessWidget {
  final DateTime date;
  final List<MoodEntry> moods;

  const _DaySection({required this.date, required this.moods});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DayHeader(date),
          const SizedBox(height: 12),
          ...moods.map((mood) => _MoodHistoryItem(entry: mood)),
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  final DateTime date;

  const _DayHeader(this.date);

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    final String label;
    if (_isSameDay(date, today)) {
      label = 'Today';
    } else if (_isSameDay(date, yesterday)) {
      label = 'Yesterday';
    } else {
      label = '${date.day}/${date.month}/${date.year}';
    }

    return Text(
      label,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _MoodHistoryItem extends StatelessWidget {
  final MoodEntry entry;

  const _MoodHistoryItem({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MoodTheme.backgroundColor(entry.mood),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(_emoji(entry.mood), style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              _label(entry.mood),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            _time(entry.timestamp),
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  String _time(DateTime t) {
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }

  String _label(MoodType mood) {
    return mood.name[0].toUpperCase() + mood.name.substring(1);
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

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Text('🕊️', style: TextStyle(fontSize: 42)),
          SizedBox(height: 12),
          Text(
            'No moods yet.\nYour reflections will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

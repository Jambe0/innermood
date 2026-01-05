import 'package:flutter/material.dart';

import '../features/habit/presentation/habit_list_page.dart';
import '../features/mood/domain/mood_type.dart';
import '../features/mood/presentation/mood_calendar_page.dart';
import '../features/mood/presentation/mood_input_page.dart';
import '../features/mood/presentation/mood_theme.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/stats/presentation/stats_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  MoodType? _previewMood;
  MoodType? _lastMood;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      MoodInputPage(
        onMoodSaved: (mood) {
          setState(() => _lastMood = mood);
        },
        onMoodChanged: (mood) {
          setState(() => _previewMood = mood);
        },
      ),
      const MoodCalendarPage(),
      const HabitListPage(),
      StatsPage(),
      const SettingsPage(),
    ];
  }

  Color _navbarBackground(BuildContext context) {
    final mood = _previewMood ?? _lastMood;

    if (_currentIndex == 0 && mood != null) {
      return MoodTheme.backgroundColor(mood);
    }

    return Theme.of(context).bottomNavigationBarTheme.backgroundColor ??
        Colors.white;
  }

  Color _navbarItemColor(BuildContext context, bool selected) {
    if (_currentIndex == 0 && _lastMood != null) {
      return Colors.black;
    }

    return selected ? Colors.black : Colors.black54;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: _navbarBackground(context),
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: _navbarItemColor(context, true),
        unselectedItemColor: _navbarItemColor(context, false),
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.sentiment_satisfied_alt),
            label: 'Mood',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_note),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.task_alt), label: 'Habits'),
          BottomNavigationBarItem(icon: Icon(Icons.auto_graph), label: 'Stats'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

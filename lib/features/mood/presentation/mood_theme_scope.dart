import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../domain/mood_type.dart';
import 'mood_theme.dart';

class MoodThemeScope extends StatelessWidget {
  final Widget child;

  const MoodThemeScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('app');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box box, _) {
        final index = box.get('last_mood');
        final mood = index == null ? null : MoodType.values[index];

        final backgroundColor = mood == null
            ? Theme.of(context).colorScheme.surface
            : MoodTheme.backgroundColor(mood);

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'InnerMood',
          theme: ThemeData(
            scaffoldBackgroundColor: backgroundColor,
            appBarTheme: AppBarTheme(
              backgroundColor: backgroundColor,
              elevation: 0,
              foregroundColor: Colors.black,
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: backgroundColor,
              selectedItemColor: Colors.black,
              unselectedItemColor: Colors.black54,
            ),
          ),
          home: child,
        );
      },
    );
  }
}

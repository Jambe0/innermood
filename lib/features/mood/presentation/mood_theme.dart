import 'package:flutter/material.dart';

import '../domain/mood_type.dart';

class MoodTheme {
  static Color snackBarColor(MoodType mood) {
    return cardColor(mood).withValues(alpha: 0.85);
  }

  static Color cardColor(MoodType mood) {
    switch (mood) {
      case MoodType.depressed:
        return Colors.blueGrey.shade300;
      case MoodType.anxious:
        return Colors.amber.shade300;
      case MoodType.sad:
        return Colors.indigo.shade300;
      case MoodType.apathetic:
        return Colors.grey.shade300;
      case MoodType.neutral:
        return Colors.teal.shade300;
      case MoodType.calm:
        return Colors.cyan.shade300;
      case MoodType.happy:
        return Colors.green.shade300;
      case MoodType.energetic:
        return Colors.orange.shade300;
      case MoodType.excited:
        return Colors.pink.shade300;
    }
  }

  static Color backgroundColor(MoodType mood) {
    switch (mood) {
      case MoodType.depressed:
        return Colors.blueGrey.shade50;
      case MoodType.anxious:
        return Colors.amber.shade50;
      case MoodType.sad:
        return Colors.indigo.shade50;
      case MoodType.apathetic:
        return Colors.grey.shade100;
      case MoodType.neutral:
        return Colors.teal.shade50;
      case MoodType.calm:
        return Colors.cyan.shade50;
      case MoodType.happy:
        return Colors.green.shade50;
      case MoodType.energetic:
        return Colors.orange.shade50;
      case MoodType.excited:
        return Colors.pink.shade50;
    }
  }
}

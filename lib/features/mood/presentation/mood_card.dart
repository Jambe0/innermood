import 'package:flutter/material.dart';

import '../domain/mood_type.dart';
import 'mood_theme.dart';

class MoodCard extends StatelessWidget {
  final MoodType mood;
  final bool selected;
  final VoidCallback onTap;

  const MoodCard({
    super.key,
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? MoodTheme.cardColor(mood) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: selected ? 0.12 : 0.06),
              blurRadius: selected ? 16 : 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_emoji(mood), style: const TextStyle(fontSize: 34)),
            const SizedBox(height: 8),
            Text(
              mood.name[0].toUpperCase() + mood.name.substring(1),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.black : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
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

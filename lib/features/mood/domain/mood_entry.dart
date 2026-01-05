import 'mood_type.dart';

class MoodEntry {
  final DateTime timestamp;
  final MoodType mood;

  const MoodEntry({required this.timestamp, required this.mood});

  int get score => _scoreMap[mood]!;

  static const Map<MoodType, int> _scoreMap = {
    MoodType.depressed: 1,
    MoodType.anxious: 2,
    MoodType.sad: 3,
    MoodType.apathetic: 4,
    MoodType.neutral: 5,
    MoodType.calm: 6,
    MoodType.happy: 7,
    MoodType.energetic: 8,
    MoodType.excited: 9,
  };
}

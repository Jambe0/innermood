import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/last_mood_storage.dart';
import '../data/mood_local_data_source.dart';
import '../domain/mood_entry.dart';
import '../domain/mood_type.dart';
import 'mood_history_page.dart';
import 'mood_selector.dart';
import 'mood_theme.dart';

class MoodInputPage extends StatefulWidget {
  final ValueChanged<MoodType>? onMoodSaved;
  final ValueChanged<MoodType?>? onMoodChanged;

  const MoodInputPage({super.key, this.onMoodSaved, this.onMoodChanged});

  @override
  State<MoodInputPage> createState() => _MoodInputPageState();
}

class _MoodInputPageState extends State<MoodInputPage> {
  MoodType? selectedMood;
  MoodType? persistedMood;

  final MoodLocalDataSource _dataSource = MoodLocalDataSource();

  @override
  void initState() {
    super.initState();
    persistedMood = LastMoodStorage.get();
  }

  Color _backgroundColor(BuildContext context) {
    final mood = selectedMood ?? persistedMood;

    if (mood == null) {
      return Theme.of(context).scaffoldBackgroundColor;
    }

    return MoodTheme.backgroundColor(mood);
  }

  Future<void> _saveMood() async {
    if (selectedMood == null) return;

    final savedMood = selectedMood!;

    _dataSource.addMood(MoodEntry(timestamp: DateTime.now(), mood: savedMood));

    await LastMoodStorage.save(savedMood);
    widget.onMoodSaved?.call(savedMood);

    setState(() {
      persistedMood = savedMood;
      selectedMood = null;
    });

    await Future.delayed(const Duration(milliseconds: 16));
    widget.onMoodChanged?.call(null);

    await Future.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: MoodTheme.snackBarColor(savedMood),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 1),
        content: const Text(
          'Mood saved',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final background = _backgroundColor(context);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        title: const Text('Check in'),
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            tooltip: 'History',
            icon: const Icon(Icons.history_toggle_off),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MoodHistoryPage()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'How are you feeling\nright now?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Capture your InnerMood daily',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 28),
              Row(
                children: const [
                  Icon(Icons.schedule, size: 14, color: Colors.black45),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'You can record multiple moods throughout the day.',
                      style: TextStyle(fontSize: 12, color: Colors.black45),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              MoodSelector(
                selectedMood: selectedMood,
                onSelected: (mood) {
                  HapticFeedback.lightImpact();
                  setState(() => selectedMood = mood);
                  widget.onMoodChanged?.call(mood);
                },
              ),
              const SizedBox(height: 32),
              _SaveMoodAction(enabled: selectedMood != null, onSave: _saveMood),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaveMoodAction extends StatelessWidget {
  final bool enabled;
  final VoidCallback onSave;

  const _SaveMoodAction({required this.enabled, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: enabled ? 1 : 0.4,
      duration: const Duration(milliseconds: 200),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: enabled ? onSave : null,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            side: BorderSide(color: Theme.of(context).colorScheme.primary),
          ),
          child: const Text(
            'Save this moment',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

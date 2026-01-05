import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About InnerMood'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'InnerMood',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 8),
            Text(
              'A gentle space for self-reflection.',
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            SizedBox(height: 28),
            Text(
              'InnerMood helps you notice and understand your emotional patterns over time.\n\n'
              'You can log moods throughout the day, track habits, and explore simple insights — all in a calm and non-judgmental way.',
              style: TextStyle(fontSize: 15, height: 1.5),
            ),
            SizedBox(height: 24),
            _SectionTitle('What you can do'),
            SizedBox(height: 12),
            _Bullet('Track moods multiple times a day'),
            _Bullet('Build and complete daily habits'),
            _Bullet('View mood trends and patterns'),
            _Bullet('Explore habit & mood insights'),
            SizedBox(height: 28),
            _SectionTitle('Your data'),
            SizedBox(height: 12),
            Text(
              'All data is stored locally on your device.\n'
              'InnerMood does not use accounts, cloud sync, analytics, or tracking.\n\n'
              'Your information never leaves your device.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
            SizedBox(height: 28),
            _SectionTitle('Important note'),
            SizedBox(height: 12),
            Text(
              'InnerMood is designed for personal reflection and well-being.\n'
              'It is not a medical application and does not provide diagnosis, treatment, or professional mental health advice.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 32),
            Divider(),
            SizedBox(height: 12),
            Text(
              'Version 1.0.0',
              style: TextStyle(fontSize: 12, color: Colors.black45),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;

  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(fontSize: 16)),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}

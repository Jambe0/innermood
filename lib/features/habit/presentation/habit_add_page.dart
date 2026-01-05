import 'package:flutter/material.dart';

class HabitAddPage extends StatefulWidget {
  const HabitAddPage({super.key});

  @override
  State<HabitAddPage> createState() => _HabitAddPageState();
}

class _HabitAddPageState extends State<HabitAddPage> {
  // State
  final TextEditingController _controller = TextEditingController();

  // Lifecycle
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New habit')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: 'Habit name'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _controller.text.isEmpty
                  ? null
                  : () {
                      Navigator.pop(context, _controller.text);
                    },
              child: const Text('Save habit'),
            ),
          ],
        ),
      ),
    );
  }
}

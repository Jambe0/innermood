import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../domain/habit.dart';

class HabitFormPage extends StatefulWidget {
  final Habit? habit;

  const HabitFormPage({super.key, this.habit});

  @override
  State<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends State<HabitFormPage> {
  // Form
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  late final FocusNode _titleFocus;

  // State
  HabitCategory _category = HabitCategory.routine;

  // Lifecycle
  @override
  void initState() {
    super.initState();

    _titleFocus = FocusNode();

    if (widget.habit != null) {
      _titleController.text = widget.habit!.title;
      _category = widget.habit!.category;
    }

    _titleController.addListener(() => setState(() {}));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _titleFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _titleFocus.dispose();
    _titleController.dispose();
    super.dispose();
  }

  // Computed
  bool get _canSubmit => _titleController.text.trim().isNotEmpty;

  // Actions
  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final box = Hive.box<Habit>('habits');

    if (widget.habit == null) {
      box.add(
        Habit(
          id: const Uuid().v4(),
          title: _titleController.text.trim(),
          category: _category,
          createdAt: DateTime.now(),
        ),
      );
    } else {
      widget.habit!
        ..title = _titleController.text.trim()
        ..category = _category
        ..save();
    }

    Navigator.pop(context);
  }

  // UI
  @override
  Widget build(BuildContext context) {
    final isEdit = widget.habit != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit habit' : 'New habit'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 24, 20, bottomInset + 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Build a habit',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Start small. Consistency matters more than intensity.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 32),
              _Section(
                title: 'Habit name',
                child: TextFormField(
                  controller: _titleController,
                  focusNode: _titleFocus,
                  autofocus: false,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'e.g. Morning walk',
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Please enter a habit name'
                      : null,
                ),
              ),
              const SizedBox(height: 28),
              _Section(
                title: 'Category',
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: HabitCategory.values.map((c) {
                    final selected = c == _category;
                    final color = _categoryColor(c);

                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _category = c);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? color.withValues(alpha: 0.15)
                              : Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: selected ? color : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _categoryIcon(c),
                              size: 18,
                              color: selected ? color : Colors.black54,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _categoryLabel(c),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: selected ? color : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 40),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _canSubmit ? 1 : 0.4,
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _canSubmit
                        ? () {
                            HapticFeedback.lightImpact();
                            _save();
                          }
                        : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      side: BorderSide(
                        color: _canSubmit
                            ? Theme.of(context).colorScheme.primary
                            : Colors.black26,
                      ),
                    ),
                    child: Text(
                      isEdit ? 'Save habit' : 'Add habit',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helpers
  IconData _categoryIcon(HabitCategory c) {
    switch (c) {
      case HabitCategory.physical:
        return Icons.directions_run;
      case HabitCategory.mental:
        return Icons.psychology;
      case HabitCategory.routine:
        return Icons.event_repeat;
      case HabitCategory.social:
        return Icons.people;
    }
  }

  Color _categoryColor(HabitCategory c) {
    switch (c) {
      case HabitCategory.physical:
        return Colors.green;
      case HabitCategory.mental:
        return Colors.blue;
      case HabitCategory.routine:
        return Colors.orange;
      case HabitCategory.social:
        return Colors.purple;
    }
  }

  String _categoryLabel(HabitCategory c) {
    switch (c) {
      case HabitCategory.physical:
        return 'Physical';
      case HabitCategory.mental:
        return 'Mental';
      case HabitCategory.routine:
        return 'Routine';
      case HabitCategory.social:
        return 'Social';
    }
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

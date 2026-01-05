import 'package:flutter/material.dart';

class MoodSaveButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback? onPressed;

  const MoodSaveButton({
    super.key,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text('Save mood', style: TextStyle(fontSize: 16)),
      ),
    );
  }
}

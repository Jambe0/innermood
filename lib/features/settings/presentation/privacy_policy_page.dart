import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text('''
InnerMood Privacy Policy

Your privacy matters.

• All mood and habit data are stored locally on your device
• No data is collected, transmitted, or shared
• No account, login, or internet connection is required
• You can delete all your data at any time via Settings

This app works fully offline and respects your personal data.
''', style: TextStyle(fontSize: 14, height: 1.6)),
        ),
      ),
    );
  }
}

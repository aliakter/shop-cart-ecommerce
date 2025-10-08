import 'package:flutter/material.dart';
import 'package:shop_cart/components/audience_preference_dialog.dart';
import 'package:shop_cart/data/runtime_prefs.dart';

class AudioLanguageFullScreen extends StatelessWidget {
  const AudioLanguageFullScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Audio Language', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Reuse the dialog's internal grid UI by embedding it in a Dialog and extracting only content.
            Expanded(
              child: AudiencePreferenceDialog(
                initialSelected: RuntimePrefs.audioLanguages.toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

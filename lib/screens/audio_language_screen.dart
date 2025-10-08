import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioLanguageScreen extends StatefulWidget {
  const AudioLanguageScreen({super.key});

  @override
  State<AudioLanguageScreen> createState() => _AudioLanguageScreenState();
}

class _AudioLanguageScreenState extends State<AudioLanguageScreen> {
  final List<Map<String, String>> _languages = const [
    {'name': 'हिन्दी', 'code': 'hi'},
    {'name': 'English', 'code': 'en'},
    {'name': 'বাংলা', 'code': 'bn'},
    {'name': 'मराठी', 'code': 'mr'},
    {'name': 'தமிழ்', 'code': 'ta'},
    {'name': 'తెలుగు', 'code': 'te'},
    {'name': 'ગુજરાતી', 'code': 'gu'},
    {'name': 'ಕನ್ನಡ', 'code': 'kn'},
    {'name': 'മലയാളം', 'code': 'ml'},
    {'name': 'ਪੰਜਾਬੀ', 'code': 'pa'},
    {'name': 'ଓଡ଼ିଆ', 'code': 'or'},
    {'name': 'অসমীয়া', 'code': 'as'},
    {'name': 'اردو', 'code': 'ur'},
  ];

  final Set<String> _selected = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList('audio_languages') ?? [];
    setState(() {
      _selected
        ..clear()
        ..addAll(existing);
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (_selected.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('audio_languages', _selected.toList());
    if (!prefs.containsKey('has_seen_audience_pref')) {
      await prefs.setBool('has_seen_audience_pref', true);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Audio Language', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.90,
                      ),
                      itemCount: _languages.length,
                      itemBuilder: (context, index) {
                        final lang = _languages[index];
                        final code = lang['code']!;
                        final name = lang['name']!;
                        final isSelected = _selected.contains(code);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selected.remove(code);
                              } else {
                                _selected.add(code);
                              }
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
                              ],
                              border: Border.all(color: isSelected ? Colors.black : Colors.transparent, width: 2),
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: Text(
                                    name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                ),
                                if (isSelected)
                                  const Positioned(
                                    top: 8,
                                    right: 8,
                                    child: CircleAvatar(
                                      radius: 12,
                                      backgroundColor: Colors.black,
                                      child: Icon(Icons.check, color: Colors.white, size: 16),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selected.isEmpty ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                      child: const Text('Save'),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
    );
  }
}

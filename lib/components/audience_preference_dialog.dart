import 'package:flutter/material.dart';

class AudiencePreferenceDialog extends StatefulWidget {
  final List<String> initialSelected;
  const AudiencePreferenceDialog({super.key, required this.initialSelected});

  @override
  State<AudiencePreferenceDialog> createState() => _AudiencePreferenceDialogState();
}

class _AudiencePreferenceDialogState extends State<AudiencePreferenceDialog> {
  final List<Map<String, String>> _languages = const [
    {'name': 'हिन्दी', 'code': 'hi', 'flag': '🇮🇳', 'subtitle': 'India • New Delhi'},
    {'name': 'English', 'code': 'en', 'flag': '🇬🇧', 'subtitle': 'United Kingdom • London'},
    {'name': 'বাংলা', 'code': 'bn', 'flag': '🇧🇩', 'subtitle': 'Bangladesh • Dhaka'},
    {'name': 'मराठी', 'code': 'mr', 'flag': '🇮🇳', 'subtitle': 'India • Mumbai'},
    {'name': 'தமிழ்', 'code': 'ta', 'flag': '🇮🇳', 'subtitle': 'India • Chennai'},
    {'name': 'తెలుగు', 'code': 'te', 'flag': '🇮🇳', 'subtitle': 'India • Hyderabad'},
    {'name': 'ગુજરાતી', 'code': 'gu', 'flag': '🇮🇳', 'subtitle': 'India • Ahmedabad'},
    {'name': 'ಕನ್ನಡ', 'code': 'kn', 'flag': '🇮🇳', 'subtitle': 'India • Bengaluru'},
    {'name': 'മലയാളം', 'code': 'ml', 'flag': '🇮🇳', 'subtitle': 'India • Kochi'},
    {'name': 'ਪੰਜਾਬੀ', 'code': 'pa', 'flag': '🇮🇳', 'subtitle': 'India • Chandigarh'},
    {'name': 'ଓଡ଼ିଆ', 'code': 'or', 'flag': '🇮🇳', 'subtitle': 'India • Bhubaneswar'},
    {'name': 'অসমীয়া', 'code': 'as', 'flag': '🇮🇳', 'subtitle': 'India • Dispur'},
    {'name': 'اردو', 'code': 'ur', 'flag': '🇵🇰', 'subtitle': 'Pakistan • Islamabad'},
  ];

  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _selected
      ..clear()
      ..addAll(widget.initialSelected);
  }

  Future<void> _save() async {
    if (_selected.isEmpty) return;
    if (mounted) {
      Navigator.of(context).pop<List<String>>(_selected.toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
  final double screenH = media.size.height;
  final double maxHeight = screenH - 100; // reduce top/bottom insets for taller look
  final double minHeight = 420;
  final double target = screenH * 0.65;
  final double dialogHeight = target.clamp(minHeight, maxHeight);
    return WillPopScope(
      onWillPop: () async => false,
      child: AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 16, 0),
        contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        title: Row(
          children: const [
            Icon(Icons.headset, color: Colors.black),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Set your audio language',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: dialogHeight,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 8.0),
                child: Text(
                  'Pick at least one to personalise your feed',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ),
        Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.05,
                  ),
          primary: false,
          shrinkWrap: false,
                  itemCount: _languages.length,
                  itemBuilder: (context, index) {
                    final lang = _languages[index];
                    final code = lang['code']!;
                    final name = lang['name']!;
                    final flag = lang['flag']!;
                    final subtitle = lang['subtitle']!;
                    final isSelected = _selected.contains(code);
                    return InkWell(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selected.remove(code);
                          } else {
                            _selected.add(code);
                          }
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
                          ],
                          border: Border.all(color: isSelected ? Colors.black : Colors.transparent, width: 2),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                              //  Text(flag, style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(Icons.check_circle, color: Colors.black, size: 18),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Text(
                            //   subtitle,
                            //   maxLines: 2,
                            //   overflow: TextOverflow.ellipsis,
                            //   style: const TextStyle(color: Colors.black54, fontSize: 12),
                            // ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selected.isEmpty ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  ),
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

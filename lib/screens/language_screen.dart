import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/local_cubit.dart';

import '../l10n/app_localizations.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String? _selectedCode;

  final languages = const [
    {'name': 'हिन्दी', 'code': 'hi'},
    {'name': 'English', 'code': 'en'},
    {'name': 'বাংলা', 'code': 'bn'},
    {'name': 'মরाठी', 'code': 'mr'},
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

  @override
  void initState() {
    super.initState();
    // Pre-select current app locale
    final currentLocale = context.read<LocalCubit>().state;
    _selectedCode = currentLocale.languageCode;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          localizations.selectLanguage,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: languages.length,
                itemBuilder: (context, index) {
                  final lang = languages[index];
                  return _buildLanguageOption(lang['name']!, lang['code']!);
                },
              ),
            ),
            ElevatedButton(
              onPressed: _selectedCode == null
                  ? null
                  : () {
                      context
                          .read<LocalCubit>()
                          .setLocale(Locale(_selectedCode!));
                      Navigator.pop(context);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                localizations.submit,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.center,
              child: Container(
                height: 6,
                width: 160,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String language, String code) {
    return ListTile(
      title: Text(language),
      trailing: Radio<String>(
        fillColor: MaterialStateProperty.all(Colors.black),
        value: code,
        groupValue: _selectedCode,
        onChanged: (value) {
          setState(() {
            _selectedCode = value;
          });
        },
      ),
      onTap: () {
        setState(() {
          _selectedCode = code;
        });
      },
    );
  }
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/localization/translation_service.dart';
import '../../core/theme/colors.dart';
import '../../main.dart';
import '../home/scan_screen.dart';

class SelectLanguage extends StatelessWidget {
  const SelectLanguage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Choose language",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            _languageTile(context, title: "English", code: "en"),
            _languageTile(context, title: "Français", code: "fr"),
            _languageTile(context, title: "Español", code: "es"),
            _languageTile(context, title: "Deutsch", code: "de"),
            _languageTile(context, title: "العربية", code: "ar"),
          ],
        ),
      ),
    );
  }

  Widget _languageTile(
      BuildContext context, {
        required String title,
        required String code,
      }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        await TranslationService.setLanguage(code);

        // 🔥 Change app locale instantly
        MyApp.setLocale(context, Locale(code));

        Navigator.pop(context, true);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.primary,
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

}

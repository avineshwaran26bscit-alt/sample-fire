import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.jetBlack,
        foregroundColor: AppColors.pureWhite,
        title: const Text('About Us', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.fireRed,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text('FW', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Firewise Awareness', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            Text('Version 1.0.0 • Educate • Prevent • Respond', style: TextStyle(fontSize: 12, color: AppColors.safetyBlue, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Firewise Awareness is an offline-first safety education app designed to help households, students, and workplaces understand fire extinguishers, prevent hazards, prepare emergency kits, and act calmly during emergencies.',
                      style: TextStyle(fontSize: 13, height: 1.45, color: muted),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.safetyBlue.withAlpha(20),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.safetyBlue.withAlpha(70)),
              ),
              child: const Text(
                'Privacy First: Accounts, checklists, Go-Bag progress, and quiz scores are stored locally in SQLite on your device using PBKDF2-HMAC-SHA256 salted hashing and Android Keystore session storage.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.fireRed.withAlpha(20),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.fireRed.withAlpha(75)),
              ),
              child: const Text(
                'Safety Disclaimer: Educational guide only. Always follow official fire department instructions and evacuate immediately if a fire is unsafe to control. In India, call 112 (Emergency) or 101 (Fire Service).',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

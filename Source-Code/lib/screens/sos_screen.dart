import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../state/app_state_controller.dart';
import '../theme/app_colors.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({super.key, required this.controller});

  final AppStateController controller;

  Future<void> _dialOrCopy(BuildContext context, String number, String label) async {
    await Clipboard.setData(ClipboardData(text: number));
    final uri = Uri(scheme: 'tel', path: number);
    final launched = await canLaunchUrl(uri) && await launchUrl(uri);
    if (context.mounted && !launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied $number ($label) to clipboard')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.fireRed,
        foregroundColor: AppColors.pureWhite,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Emergency SOS — India', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            Text('Alert, Evacuate & Call 112 immediately', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _EmergencyNumberCard(
                    label: 'ALL EMERGENCY',
                    number: '112',
                    subtitle: 'India National Line',
                    color: AppColors.fireRed,
                    onTap: () => _dialOrCopy(context, '112', 'India Emergency'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _EmergencyNumberCard(
                    label: 'FIRE SERVICE',
                    number: '101',
                    subtitle: 'Direct Fire Dept',
                    color: AppColors.safetyBlue,
                    onTap: () => _dialOrCopy(context, '101', 'Fire Service'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('When You Discover a Fire', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 12),
                    _StepRow('1', 'Raise the Alarm', 'Shout "FIRE!" loudly, press the nearest manual call point, and warn everyone around you.', AppColors.fireRed, muted),
                    _StepRow('2', 'Evacuate Safely', 'Use stairs only (never elevators). Stay low under smoke and close doors behind you.', AppColors.safetyBlue, muted),
                    _StepRow('3', 'Call 112 from Safety', 'Once outside, call 112 (or 101). Do not stop to pack bags or record videos.', AppColors.jetBlack, muted),
                    _StepRow('4', 'Gather & Account', 'Meet at your assembly point, count everyone, and never re-enter until cleared.', AppColors.deepRed, muted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.safetyBlue.withAlpha(20),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.safetyBlue.withAlpha(75)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WHAT TO TELL THE 112 OPERATOR', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.safetyBlue)),
                  SizedBox(height: 6),
                  Text(
                    '• Exact address, building name, floor & nearest landmark\n'
                    '• What is burning (kitchen, electrical, vehicle, gas leak)\n'
                    '• Whether anyone is trapped or injured\n'
                    '• Stay on the line until told to hang up',
                    style: TextStyle(fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Important Fire Safety Rules', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 8),
                    Text(
                      '• Never leave cooking unattended; turn off stoves and LPG valves.\n'
                      '• Do not overload plug sockets or use frayed cables.\n'
                      '• Never throw water on electrical or cooking oil fires.\n'
                      '• Keep 2 exit routes clear and flammables away from heat.\n'
                      '• Always raise the alarm first before any other action.',
                      style: TextStyle(fontSize: 12, height: 1.45, color: muted),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.fireRed, borderRadius: BorderRadius.circular(18)),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WHEN NOT TO ATTEMPT EXTINGUISHING', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                  SizedBox(height: 6),
                  Text(
                    '• Fire is larger than a small bin or taller than you\n'
                    '• Thick smoke makes it hard to breathe or see\n'
                    '• Exit behind you is blocked or getting hot\n'
                    '• Wrong extinguisher class, empty unit, or unknown fuel\n'
                    '• Gas cylinders, chemicals, or explosives are involved',
                    style: TextStyle(color: Colors.white, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('WHY EVACUATION IS IMPORTANT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.safetyBlue)),
                    const SizedBox(height: 6),
                    Text(
                      'Fires double in size within seconds, and toxic smoke is often more dangerous than flames. Leaving early keeps exit paths safe before visibility drops. Belongings can be replaced — human life cannot.',
                      style: TextStyle(fontSize: 12, height: 1.45, color: muted),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyNumberCard extends StatelessWidget {
  const _EmergencyNumberCard({required this.label, required this.number, required this.subtitle, required this.color, required this.onTap});
  final String label;
  final String number;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: color.withAlpha(110)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color)),
              const SizedBox(height: 4),
              Text(number, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              Text(subtitle, style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow(this.numText, this.title, this.desc, this.color, this.muted);
  final String numText;
  final String title;
  final String desc;
  final Color color;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
            child: Text(numText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                Text(desc, style: TextStyle(fontSize: 12, color: muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

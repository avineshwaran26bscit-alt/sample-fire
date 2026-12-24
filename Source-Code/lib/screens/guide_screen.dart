import 'package:flutter/material.dart';
import '../data/fire_catalog_data.dart';
import '../state/app_state_controller.dart';
import '../theme/app_colors.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key, required this.controller});

  final AppStateController controller;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  String _selectedCode = 'A';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final selectedClass = FireCatalogData.fireClasses.firstWhere((c) => c.code == _selectedCode);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.jetBlack,
        foregroundColor: AppColors.pureWhite,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Extinguisher Guide', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            Text('Fire classes A–D, Electrical & P.A.S.S.', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Fire Classes')),
                ButtonSegment(value: 1, label: Text('P.A.S.S. Steps')),
              ],
              selected: {widget.controller.guideSubTab},
              onSelectionChanged: (sel) => widget.controller.openGuide(subTab: sel.first),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) return AppColors.safetyBlue;
                  return Colors.transparent;
                }),
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) return AppColors.pureWhite;
                  return null;
                }),
              ),
            ),
            const SizedBox(height: 16),

            if (widget.controller.guideSubTab == 0) ...[
              Row(
                children: FireCatalogData.fireClasses.map((fc) {
                  final active = fc.code == _selectedCode;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => _selectedCode = fc.code),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: active ? fc.color : (isDark ? AppColors.darkCard : AppColors.pureWhite),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: active ? fc.color : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                          ),
                          child: Text(
                            fc.shortLabel,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w800, color: active ? Colors.white : null),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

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
                            decoration: BoxDecoration(color: selectedClass.color, borderRadius: BorderRadius.circular(14)),
                            alignment: Alignment.center,
                            child: Text(
                              selectedClass.code == 'E' ? '⚡' : selectedClass.code,
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(selectedClass.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                const SizedBox(height: 2),
                                Text(selectedClass.description, style: TextStyle(fontSize: 12, color: muted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('Examples: ${selectedClass.examples}', style: const TextStyle(fontSize: 12)),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.safetyBlue.withAlpha(22),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.safetyBlue.withAlpha(80)),
                        ),
                        child: Text(
                          'Recommended: ${selectedClass.recommended}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.safetyBlue),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.fireRed.withAlpha(22),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.fireRed.withAlpha(85)),
                        ),
                        child: Text(
                          'Warning: ${selectedClass.warning}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.fireRed),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('COMMON EXTINGUISHER TYPES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      ...FireCatalogData.agents.map((a) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(a.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: isDark && a.accentColor == AppColors.jetBlack ? Colors.white : a.accentColor)),
                                Text(a.classes, style: TextStyle(fontSize: 12, color: muted)),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.safetyBlue.withAlpha(22),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.safetyBlue.withAlpha(80)),
                ),
                child: Text(
                  'Before You Start (${widget.controller.passCompleted.length}/4 practiced): Only fight a fire if it is small, you have a clear exit behind you, and you have the right extinguisher class.',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 12),

              ...FireCatalogData.passSteps.map((s) {
                final done = widget.controller.passCompleted.contains(s.order);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: done ? AppColors.safetyBlue : (isDark ? AppColors.darkBorder : AppColors.lightBorder)),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => widget.controller.togglePassStep(s.order),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: done ? AppColors.safetyBlue : AppColors.fireRed,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    done ? '✓' : s.letter,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${s.order + 1}. ${s.title}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                                      Text(s.description, style: TextStyle(fontSize: 12, color: muted)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text('Quick Tip: ${s.tip}', style: const TextStyle(fontSize: 12, color: AppColors.safetyBlue, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('Safety Warning: ${s.warning}', style: const TextStyle(fontSize: 12, color: AppColors.fireRed, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.fireRed, borderRadius: BorderRadius.circular(18)),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('STOP & EVACUATE IMMEDIATELY IF:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                    SizedBox(height: 6),
                    Text(
                      '• The fire grows taller than you or spreads fast\n'
                      '• Thick dark smoke fills the room\n'
                      '• Your extinguisher runs empty or malfunctions\n'
                      '• You are unsure what fuel is burning\n\n'
                      'Close the door behind you, evacuate, and call 112 / 101.',
                      style: TextStyle(color: Colors.white, fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

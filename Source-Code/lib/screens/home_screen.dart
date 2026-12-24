import 'package:flutter/material.dart';
import '../state/app_state_controller.dart';
import '../theme/app_colors.dart';
import 'about_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final AppStateController controller;

  @override
  Widget build(BuildContext context) {
    final pct = (controller.readinessScore * 100).round();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final firstName = controller.currentUser?.firstName ?? 'Guest';

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Dashboard Header (Jet Black + Fire Red + Safety Blue)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.jetBlack,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.fireRed,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.local_fire_department_rounded, color: AppColors.pureWhite),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Firewise', style: TextStyle(color: AppColors.pureWhite, fontSize: 17, fontWeight: FontWeight.w800)),
                            Text('Hi, $firstName', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Toggle Light/Dark theme',
                        onPressed: () => controller.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
                        icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: AppColors.pureWhite),
                      ),
                      FilledButton(
                        onPressed: () => controller.setTab(3),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.fireRed,
                          foregroundColor: AppColors.pureWhite,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('SOS 112', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                      ),
                      IconButton(
                        tooltip: 'Sign out',
                        onPressed: controller.logout,
                        icon: const Icon(Icons.logout_rounded, color: AppColors.pureWhite, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(20),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withAlpha(30)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Safety Readiness', style: TextStyle(color: Colors.white70, fontSize: 12)),
                              const SizedBox(height: 2),
                              Text('$pct% Ready', style: const TextStyle(color: AppColors.pureWhite, fontSize: 24, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text(
                                '${controller.lifeSafetyDoneCount}/${controller.lifeSafetyItems.length} checks • ${controller.passCompleted.length}/4 P.A.S.S.',
                                style: const TextStyle(color: Color(0xFF90CAF9), fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 64,
                          height: 64,
                          child: CircularProgressIndicator(
                            value: controller.readinessScore,
                            strokeWidth: 7,
                            backgroundColor: Colors.white24,
                            color: const Color(0xFF42A5F5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Awareness Stats Strip
                  const Row(
                    children: [
                      Expanded(child: _StatCard(value: '6–8 ft', label: 'Safe spray\ndistance', color: AppColors.fireRed)),
                      SizedBox(width: 8),
                      Expanded(child: _StatCard(value: '1× / mo', label: 'Gauge\ninspection', color: AppColors.safetyBlue)),
                      SizedBox(width: 8),
                      Expanded(child: _StatCard(value: '2 Exits', label: 'Keep clear\nalways', color: AppColors.jetBlack)),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Important Safety Reminders
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('IMPORTANT REMINDERS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                              Text(
                                '${controller.activeRemindersCount} active',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.safetyBlue),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ...controller.reminders.map((r) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => controller.toggleReminder(r.id),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: r.done ? Colors.transparent : r.color.withAlpha(80)),
                                      color: r.done ? (isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt) : Colors.transparent,
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            color: r.done ? AppColors.safetyBlue : r.color,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Icon(r.done ? Icons.check_rounded : Icons.priority_high_rounded, color: Colors.white, size: 14),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                r.title,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  decoration: r.done ? TextDecoration.lineThrough : null,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(r.note, style: TextStyle(fontSize: 12, color: muted)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text('SAFETY HUB', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: muted)),
                  const SizedBox(height: 10),

                  // 1. Fire Safety
                  _HubTile(
                    icon: Icons.verified_user_rounded,
                    color: AppColors.jetBlack,
                    title: 'Fire Safety',
                    subtitle: 'Exits, alarms, routes & extinguisher checks • ${controller.lifeSafetyDoneCount}/${controller.lifeSafetyItems.length}',
                    onTap: () => controller.openPrepare(subTab: 0),
                  ),
                  const SizedBox(height: 10),

                  // 2. Extinguisher Guide
                  _HubTile(
                    icon: Icons.local_fire_department_rounded,
                    color: AppColors.fireRed,
                    title: 'Extinguisher Guide',
                    subtitle: 'Classes A, B, C, D, Electrical & P.A.S.S. 4-step trainer',
                    onTap: () => controller.openGuide(subTab: 0),
                  ),
                  const SizedBox(height: 10),

                  // 3. Emergency Tips (Safety Blue banner)
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => controller.setTab(3),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppColors.safetyBlue, AppColors.deepBlue]),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: Colors.white, size: 18),
                              SizedBox(width: 6),
                              Text('EMERGENCY TIPS', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                              Spacer(),
                              Text('R.A.C.E. • 112', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700)),
                            ],
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Keep a clear exit behind you before fighting a small fire. If flames grow taller than you, evacuate and call 112.',
                            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 4. Safety Quiz & 5. About Us
                  Row(
                    children: [
                      Expanded(
                        child: _CompactHubCard(
                          icon: Icons.quiz_rounded,
                          color: AppColors.safetyBlue,
                          title: 'Safety Quiz',
                          subtitle: '15 fire drills',
                          onTap: () => controller.openPrepare(subTab: 2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CompactHubCard(
                          icon: Icons.info_outline_rounded,
                          color: AppColors.fireRed,
                          title: 'About Us',
                          subtitle: 'Mission & info',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AboutScreen()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: isDark && color == AppColors.jetBlack ? Colors.white : color)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkMuted : AppColors.lightMuted)),
          ],
        ),
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _CompactHubCard extends StatelessWidget {
  const _CompactHubCard({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: color.withAlpha(28), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              Text(subtitle, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

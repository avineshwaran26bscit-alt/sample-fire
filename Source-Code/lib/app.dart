import 'package:flutter/material.dart';
import 'screens/auth_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/home_screen.dart';
import 'screens/prepare_screen.dart';
import 'screens/sos_screen.dart';
import 'state/app_state_controller.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class FirewiseApp extends StatelessWidget {
  const FirewiseApp({super.key, required this.controller});

  final AppStateController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Firewise Awareness',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          home: controller.currentUser == null
              ? AuthScreen(controller: controller)
              : _MainShell(controller: controller),
        );
      },
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({required this.controller});

  final AppStateController controller;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(controller: controller),
      GuideScreen(controller: controller),
      PrepareScreen(controller: controller),
      SosScreen(controller: controller),
    ];

    return Scaffold(
      body: IndexedStack(
        index: controller.currentTabIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: controller.currentTabIndex,
        onDestinationSelected: controller.setTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.fireRed),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_fire_department_outlined),
            selectedIcon: Icon(Icons.local_fire_department_rounded, color: AppColors.fireRed),
            label: 'Guide',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded, color: AppColors.fireRed),
            label: 'Prepare',
          ),
          NavigationDestination(
            icon: Icon(Icons.call_outlined),
            selectedIcon: Icon(Icons.call_rounded, color: AppColors.fireRed),
            label: 'SOS',
          ),
        ],
      ),
    );
  }
}

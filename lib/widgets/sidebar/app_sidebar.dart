import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/pomodoro_provider.dart';
import 'sidebar_nav_item.dart';

class _NavItem {
  final String label;
  final IconData icon;
  final String path;
  const _NavItem(this.label, this.icon, this.path);
}

class AppSidebar extends ConsumerWidget {
  final String currentPath;

  const AppSidebar({super.key, required this.currentPath});

  static const _baseNavItems = [
    _NavItem('Dashboard', Icons.dashboard_outlined, '/dashboard'),
    _NavItem('Subjects', Icons.book_outlined, '/subjects'),
    _NavItem('Timer', Icons.timer_outlined, '/timer'),
    _NavItem('Sessions', Icons.list_alt_outlined, '/sessions'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(pomodoroTimerProvider);
    final showNews = timer.phase == PomodoroPhase.rest;
    final navItems = [
      ..._baseNavItems,
      if (showNews) const _NavItem('News', Icons.newspaper_outlined, '/news'),
    ];

    return Container(
      width: 240,
      color: AppColors.sidebarBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App name
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.school,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Text('Study Buddy', style: AppTextStyles.headingSmall),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: navItems.map((item) {
                  final isActive = currentPath.startsWith(item.path);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: SidebarNavItem(
                      icon: item.icon,
                      label: item.label,
                      isActive: isActive,
                      onTap: () => context.go(item.path),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Term 4 · 2024', style: AppTextStyles.caption),
          ),
        ],
      ),
    );
  }
}

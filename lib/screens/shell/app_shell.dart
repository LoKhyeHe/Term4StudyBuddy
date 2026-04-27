import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/common/digital_companion.dart';
import '../../widgets/sidebar/app_sidebar.dart';

class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Row(
        children: [
          AppSidebar(currentPath: location),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            child: Stack(
              children: [
                ColoredBox(color: AppColors.surfacePanel, child: child),
                const Positioned.fill(
                  child: IgnorePointer(child: DigitalCompanion()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

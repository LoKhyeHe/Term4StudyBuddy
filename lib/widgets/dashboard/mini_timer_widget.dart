import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/pomodoro_provider.dart';
import '../common/app_card.dart';
import '../timer/pomodoro_ring.dart';

class MiniTimerWidget extends ConsumerWidget {
  const MiniTimerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(pomodoroTimerProvider);

    final ringColor = switch (timer.phase) {
      PomodoroPhase.rest => AppColors.success,
      _ => AppColors.accent,
    };

    final phaseLabel = switch (timer.phase) {
      PomodoroPhase.work => 'Work',
      PomodoroPhase.rest => 'Rest',
      PomodoroPhase.idle => 'Ready',
    };

    return AppCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PomodoroRing(
            progress: timer.progress,
            ringColor: ringColor,
            size: 120,
            child: Text(
              timer.formattedTime,
              style: AppTextStyles.headingSmall.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$phaseLabel · ${_settingsLabel(timer)}',
            style: AppTextStyles.bodySmall,
          ),
          if (timer.completedPomodoros > 0) ...[
            const SizedBox(height: 4),
            Text(
              '${timer.completedPomodoros} done today',
              style: AppTextStyles.caption,
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.go('/timer'),
              child: const Text('Open Timer'),
            ),
          ),
        ],
      ),
    );
  }

  String _settingsLabel(PomodoroState timer) {
    final mins = timer.totalSeconds ~/ 60;
    return '$mins min';
  }
}

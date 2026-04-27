import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/pomodoro_provider.dart';
import '../../widgets/timer/interval_selector.dart';
import '../../widgets/timer/pomodoro_ring.dart';

class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(pomodoroTimerProvider);
    final settings = ref.watch(pomodoroSettingsProvider);
    final timerNotifier = ref.read(pomodoroTimerProvider.notifier);
    final settingsNotifier = ref.read(pomodoroSettingsProvider.notifier);

    final ringColor = switch (timer.phase) {
      PomodoroPhase.rest => AppColors.success,
      _ => AppColors.accent,
    };

    final phaseLabel = switch (timer.phase) {
      PomodoroPhase.work => 'WORK',
      PomodoroPhase.rest => 'REST',
      PomodoroPhase.idle => 'READY',
    };

    final phaseLabelColor = switch (timer.phase) {
      PomodoroPhase.rest => AppColors.success,
      _ => AppColors.accent,
    };

    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('Pomodoro Timer', style: AppTextStyles.headingMedium),
                const SizedBox(height: 32),

                // Phase chip
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: phaseLabelColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: phaseLabelColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    phaseLabel,
                    style: GoogleFontsStyle.labelChip(phaseLabelColor),
                  ),
                ),
                const SizedBox(height: 32),

                // Ring
                PomodoroRing(
                  progress: timer.progress,
                  ringColor: ringColor,
                  size: 280,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        timer.formattedTime,
                        style: AppTextStyles.timerDisplay,
                      ),
                      Text(
                        timer.phase == PomodoroPhase.rest
                            ? 'Take a break'
                            : 'Focus time',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Reset
                    _IconBtn(
                      icon: Icons.refresh_rounded,
                      onTap: timerNotifier.reset,
                      tooltip: 'Reset',
                    ),
                    const SizedBox(width: 16),

                    // Play / Pause
                    SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: timer.isRunning
                            ? timerNotifier.pause
                            : timerNotifier.start,
                        icon: Icon(
                          timer.isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 22,
                        ),
                        label: Text(timer.isRunning ? 'Pause' : 'Start'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (timer.phase != PomodoroPhase.rest)
                  OutlinedButton.icon(
                    onPressed: timerNotifier.startBreakNow,
                    icon: const Icon(Icons.self_improvement_rounded),
                    label: const Text('Start Break Now'),
                  ),
                const SizedBox(height: 12),

                // Pomodoros completed
                if (timer.completedPomodoros > 0)
                  Text(
                    '${timer.completedPomodoros} pomodoro${timer.completedPomodoros == 1 ? '' : 's'} completed',
                    style: AppTextStyles.bodySmall,
                  ),

                const SizedBox(height: 40),
                const Divider(),
                const SizedBox(height: 24),

                // Interval selectors
                IntervalSelector(
                  label: 'Work interval',
                  options: const [10, 15, 25, 30, 45],
                  selected: settings.workMinutes,
                  onChanged: (v) {
                    settingsNotifier.setWorkMinutes(v);
                    if (!timer.isRunning) timerNotifier.applyNewSettings();
                  },
                ),
                const SizedBox(height: 20),
                IntervalSelector(
                  label: 'Rest interval',
                  options: const [5, 10, 15],
                  selected: settings.restMinutes,
                  onChanged: (v) {
                    settingsNotifier.setRestMinutes(v);
                  },
                ),
                const SizedBox(height: 24),

                // Auto-start toggle
                _ToggleRow(
                  label: 'Auto-start rest',
                  value: settings.autoStartRest,
                  onChanged: settingsNotifier.setAutoStartRest,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GoogleFontsStyle {
  static TextStyle labelChip(Color color) {
    return TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: color,
      letterSpacing: 1.2,
    );
  }
}

class _IconBtn extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _IconBtn({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  State<_IconBtn> createState() => _IconBtnState();
}

class _IconBtnState extends State<_IconBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _hovered ? AppColors.bgSecondary : AppColors.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.bgDivider),
            ),
            child: Icon(widget.icon, size: 20, color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        const Spacer(),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.accent,
          activeTrackColor: AppColors.accentSoft,
          inactiveThumbColor: AppColors.textMuted,
          inactiveTrackColor: AppColors.bgDivider,
        ),
      ],
    );
  }
}

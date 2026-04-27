import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_text_styles.dart';
import '../../providers/revision_provider.dart';
import '../../providers/subject_provider.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/dashboard/mini_timer_widget.dart';
import '../../widgets/dashboard/recent_sessions_list.dart';
import '../../widgets/dashboard/stats_card.dart';
import '../../widgets/dashboard/subject_progress_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalMinutes = ref.watch(totalStudyMinutesProvider);
    final weeklyCount = ref.watch(weeklySessionCountProvider);
    final subjects = ref.watch(subjectNotifierProvider);
    final allSessions = ref.watch(revisionsProvider);

    final totalHours = totalMinutes ~/ 60;
    final remainingMins = totalMinutes % 60;
    final timeLabel = totalHours > 0
        ? '${totalHours}h ${remainingMins}m'
        : '${totalMinutes}m';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dashboard', style: AppTextStyles.headingMedium),
          const SizedBox(height: 4),
          Text('Track your revision progress', style: AppTextStyles.bodySmall),
          const SizedBox(height: 24),

          // Stats row
          LayoutBuilder(builder: (context, constraints) {
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: _cardWidth(constraints.maxWidth),
                  child: StatsCard(
                    icon: Icons.access_time_outlined,
                    value: timeLabel,
                    label: 'Total Study Time',
                  ),
                ),
                SizedBox(
                  width: _cardWidth(constraints.maxWidth),
                  child: StatsCard(
                    icon: Icons.calendar_today_outlined,
                    value: weeklyCount.toString(),
                    label: 'Sessions This Week',
                  ),
                ),
                SizedBox(
                  width: _cardWidth(constraints.maxWidth),
                  child: StatsCard(
                    icon: Icons.book_outlined,
                    value: subjects.length.toString(),
                    label: 'Active Subjects',
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 32),

          // Recent sessions + mini timer
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth > 700;
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader('Recent Sessions'),
                        const SizedBox(height: 12),
                        const RecentSessionsList(limit: 6),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  SizedBox(
                    width: 220,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader('Pomodoro'),
                        const SizedBox(height: 12),
                        const MiniTimerWidget(),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader('Pomodoro'),
                const SizedBox(height: 12),
                const MiniTimerWidget(),
                const SizedBox(height: 24),
                const SectionHeader('Recent Sessions'),
                const SizedBox(height: 12),
                const RecentSessionsList(limit: 6),
              ],
            );
          }),
          const SizedBox(height: 32),

          // Subject progress
          if (subjects.isNotEmpty) ...[
            const SectionHeader('Subject Progress'),
            const SizedBox(height: 12),
            LayoutBuilder(builder: (context, constraints) {
              final crossAxis = constraints.maxWidth > 600 ? 2 : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxis,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 3.5,
                ),
                itemCount: subjects.length,
                itemBuilder: (_, i) {
                  final subject = subjects[i];
                  final subjectSessions = ref
                      .watch(revisionsForSubjectProvider(subject.id));
                  final subjectMins = subjectSessions.fold(
                      0, (s, r) => s + r.durationMinutes);
                  final fraction = allSessions.isEmpty
                      ? 0.0
                      : subjectSessions.length / allSessions.length;
                  return SubjectProgressCard(
                    subject: subject,
                    sessionCount: subjectSessions.length,
                    totalMinutes: subjectMins,
                    progressFraction: fraction,
                  );
                },
              );
            }),
          ],
        ],
      ),
    );
  }

  double _cardWidth(double available) {
    if (available > 800) return (available - 48) / 3;
    if (available > 500) return (available - 16) / 2;
    return available;
  }
}

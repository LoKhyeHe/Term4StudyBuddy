import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/revision_provider.dart';
import '../../providers/subject_provider.dart';
import '../common/app_card.dart';

class RecentSessionsList extends ConsumerWidget {
  final int limit;

  const RecentSessionsList({super.key, this.limit = 5});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(revisionsProvider).take(limit).toList();
    final subjects = ref.watch(subjectNotifierProvider);

    if (sessions.isEmpty) {
      return AppCard(
        child: Center(
          child: Text('No sessions yet', style: AppTextStyles.bodySmall),
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: sessions.asMap().entries.map((entry) {
          final i = entry.key;
          final session = entry.value;
          final subject = subjects
              .where((s) => s.id == session.subjectId)
              .firstOrNull;
          Color dotColor;
          try {
            final hex =
                (subject?.colorHex ?? '#D97706').replaceFirst('#', '');
            dotColor = Color(int.parse('FF$hex', radix: 16));
          } catch (_) {
            dotColor = AppColors.accent;
          }

          return Column(
            children: [
              if (i > 0) const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(subject?.name ?? 'Unknown',
                              style: AppTextStyles.bodyLarge),
                          Text(
                            DateFormat('MMM d, HH:mm').format(session.date),
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.bgSecondary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${session.durationMinutes}m',
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

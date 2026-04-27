import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/subject.dart';
import '../common/app_card.dart';

class SubjectCard extends StatelessWidget {
  final Subject subject;
  final int topicCount;
  final int sessionCount;
  final int totalMinutes;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const SubjectCard({
    super.key,
    required this.subject,
    required this.topicCount,
    required this.sessionCount,
    required this.totalMinutes,
    required this.onTap,
    required this.onDelete,
  });

  Color get _color {
    try {
      final hex = subject.colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return AppColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  subject.name,
                  style: AppTextStyles.headingSmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 16),
                color: AppColors.textMuted,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Delete subject',
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat(
                  label: 'Topics',
                  value: topicCount.toString()),
              const SizedBox(width: 20),
              _Stat(
                  label: 'Sessions',
                  value: sessionCount.toString()),
              const SizedBox(width: 20),
              _Stat(
                  label: 'Minutes',
                  value: totalMinutes.toString()),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: AppTextStyles.headingSmall
                .copyWith(color: AppColors.textPrimary)),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

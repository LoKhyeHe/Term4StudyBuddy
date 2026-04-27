import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/subject.dart';
import '../common/app_card.dart';

class SubjectProgressCard extends StatelessWidget {
  final Subject subject;
  final int sessionCount;
  final int totalMinutes;
  final double progressFraction;

  const SubjectProgressCard({
    super.key,
    required this.subject,
    required this.sessionCount,
    required this.totalMinutes,
    required this.progressFraction,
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
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 44,
            decoration: BoxDecoration(
              color: _color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject.name, style: AppTextStyles.headingSmall),
                const SizedBox(height: 2),
                Text(
                  '$sessionCount session${sessionCount == 1 ? '' : 's'} · $totalMinutes min',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progressFraction.clamp(0.0, 1.0),
                    backgroundColor: AppColors.bgDivider,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(_color),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

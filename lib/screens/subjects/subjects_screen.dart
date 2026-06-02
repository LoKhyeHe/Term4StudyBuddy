import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/subject_provider.dart';
import '../../widgets/subjects/add_subject_dialog.dart';
import '../../widgets/subjects/kanban_column.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 16),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Study Log', style: AppTextStyles.headingMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Track what you\'ve studied across each subject',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const AddSubjectDialog(),
                ),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('New Subject'),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // ── Board ──
        Expanded(
          child: subjects.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.view_kanban_outlined,
                          size: 48, color: AppColors.textMuted),
                      const SizedBox(height: 16),
                      Text('No subjects yet',
                          style: AppTextStyles.headingSmall),
                      const SizedBox(height: 8),
                      Text(
                        'Create a subject to start logging your study.',
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => showDialog(
                          context: context,
                          builder: (_) => const AddSubjectDialog(),
                        ),
                        child: const Text('New Subject'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...subjects.map(
                          (subject) => KanbanColumn(subject: subject),
                        ),

                        // ── Add column button ──
                        _AddColumnButton(
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => const AddSubjectDialog(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _AddColumnButton extends StatefulWidget {
  final VoidCallback onTap;
  const _AddColumnButton({required this.onTap});

  @override
  State<_AddColumnButton> createState() => _AddColumnButtonState();
}

class _AddColumnButtonState extends State<_AddColumnButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 200,
          decoration: BoxDecoration(
            color: _hovered ? AppColors.bgSecondary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  _hovered ? AppColors.bgDivider : AppColors.bgDivider.withValues(alpha: 0.5),
              style: BorderStyle.solid,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded,
                    size: 24, color: AppColors.textMuted),
                const SizedBox(height: 8),
                Text('Add Subject', style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_text_styles.dart';
import '../../providers/revision_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/topic_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/subjects/add_subject_dialog.dart';
import '../../widgets/subjects/subject_card.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectNotifierProvider);

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            'Subjects',
            trailing: FilledButton.icon(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const AddSubjectDialog(),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('New Subject'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${subjects.length} subject${subjects.length == 1 ? '' : 's'}',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 24),
          Expanded(
            child: subjects.isEmpty
                ? EmptyState(
                    icon: Icons.book_outlined,
                    title: 'No subjects yet',
                    subtitle: 'Add a subject to start tracking your revision.',
                    action: FilledButton(
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => const AddSubjectDialog(),
                      ),
                      child: const Text('Add Subject'),
                    ),
                  )
                : LayoutBuilder(builder: (context, constraints) {
                    final crossAxis =
                        constraints.maxWidth > 600 ? 2 : 1;
                    return GridView.builder(
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxis,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 2.6,
                      ),
                      itemCount: subjects.length,
                      itemBuilder: (context, i) {
                        final subject = subjects[i];
                        final topics = ref
                            .watch(topicsForSubjectProvider(subject.id));
                        final sessions = ref.watch(
                            revisionsForSubjectProvider(subject.id));
                        final totalMin = sessions.fold(
                            0, (s, r) => s + r.durationMinutes);
                        return SubjectCard(
                          subject: subject,
                          topicCount: topics.length,
                          sessionCount: sessions.length,
                          totalMinutes: totalMin,
                          onTap: () =>
                              context.go('/subjects/${subject.id}'),
                          onDelete: () => ref
                              .read(subjectNotifierProvider.notifier)
                              .deleteSubject(subject.id),
                        );
                      },
                    );
                  }),
          ),
        ],
      ),
    );
  }
}

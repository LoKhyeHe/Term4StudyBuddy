import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/revision_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/topic_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/subjects/topic_list_tile.dart';
import '../sessions/log_session_dialog.dart';

class SubjectDetailScreen extends ConsumerStatefulWidget {
  final String subjectId;

  const SubjectDetailScreen({super.key, required this.subjectId});

  @override
  ConsumerState<SubjectDetailScreen> createState() =>
      _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends ConsumerState<SubjectDetailScreen> {
  final _topicController = TextEditingController();
  bool _addingTopic = false;

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  void _submitTopic() {
    final name = _topicController.text.trim();
    if (name.isEmpty) return;
    ref
        .read(topicNotifierProvider.notifier)
        .addTopic(widget.subjectId, name);
    _topicController.clear();
    setState(() => _addingTopic = false);
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectNotifierProvider);
    final subject =
        subjects.where((s) => s.id == widget.subjectId).firstOrNull;

    if (subject == null) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => context.go('/subjects'));
      return const SizedBox.shrink();
    }

    final topics =
        ref.watch(topicsForSubjectProvider(widget.subjectId));
    final sessions =
        ref.watch(revisionsForSubjectProvider(widget.subjectId));

    Color subjectColor;
    try {
      final hex = subject.colorHex.replaceFirst('#', '');
      subjectColor = Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      subjectColor = AppColors.accent;
    }

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back + title
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                onPressed: () => context.go('/subjects'),
                color: AppColors.textSecondary,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 12),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: subjectColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(subject.name, style: AppTextStyles.headingMedium),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) =>
                      LogSessionDialog(preselectedSubjectId: subject.id),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Log Session'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${sessions.length} sessions · ${sessions.fold(0, (s, r) => s + r.durationMinutes)} min total',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 28),

          // Topics section
          Row(
            children: [
              Text('Topics', style: AppTextStyles.headingSmall),
              const Spacer(),
              if (!_addingTopic)
                TextButton.icon(
                  onPressed: () => setState(() => _addingTopic = true),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Topic'),
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.accent),
                ),
            ],
          ),
          const SizedBox(height: 8),

          if (_addingTopic) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _topicController,
                    autofocus: true,
                    decoration: const InputDecoration(
                        hintText: 'Topic name...'),
                    onSubmitted: (_) => _submitTopic(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                    onPressed: _submitTopic,
                    child: const Text('Add')),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    _topicController.clear();
                    setState(() => _addingTopic = false);
                  },
                  child: const Text('Cancel'),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          Expanded(
            child: topics.isEmpty
                ? EmptyState(
                    icon: Icons.notes_outlined,
                    title: 'No topics yet',
                    subtitle: 'Break this subject into topics to track revision.',
                  )
                : ReorderableListView.builder(
                    itemCount: topics.length,
                    onReorder: (oldIndex, newIndex) {
                      // ReorderableListView passes newIndex after removal,
                      // so adjust when moving downward
                      if (newIndex > oldIndex) newIndex -= 1;
                      ref
                          .read(topicNotifierProvider.notifier)
                          .reorder(widget.subjectId, oldIndex, newIndex);
                    },
                    buildDefaultDragHandles: false,
                    itemBuilder: (context, i) {
                      final topic = topics[i];
                      final topicSessions = sessions
                          .where((s) => s.topicId == topic.id)
                          .length;
                      return ReorderableDragStartListener(
                        key: ValueKey(topic.id),
                        index: i,
                        child: TopicListTile(
                          topic: topic,
                          sessionCount: topicSessions,
                          onDelete: () => ref
                              .read(topicNotifierProvider.notifier)
                              .deleteTopic(topic.id, widget.subjectId),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

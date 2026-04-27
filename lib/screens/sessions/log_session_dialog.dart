import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_text_styles.dart';
import '../../providers/revision_provider.dart';
import '../../providers/subject_provider.dart';
import '../../providers/topic_provider.dart';

class LogSessionDialog extends ConsumerStatefulWidget {
  final String? preselectedSubjectId;

  const LogSessionDialog({super.key, this.preselectedSubjectId});

  @override
  ConsumerState<LogSessionDialog> createState() => _LogSessionDialogState();
}

class _LogSessionDialogState extends ConsumerState<LogSessionDialog> {
  String? _subjectId;
  String? _topicId;
  int _durationMinutes = 25;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _subjectId = widget.preselectedSubjectId;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_subjectId == null) return;
    ref.read(revisionNotifierProvider.notifier).addSession(
          subjectId: _subjectId!,
          topicId: _topicId,
          durationMinutes: _durationMinutes,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectNotifierProvider);
    final topics = _subjectId != null
        ? ref.watch(topicsForSubjectProvider(_subjectId!))
        : <dynamic>[];

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Log Revision Session', style: AppTextStyles.headingSmall),
              const SizedBox(height: 20),

              // Subject
              DropdownButtonFormField<String>(
                value: _subjectId,
                decoration: const InputDecoration(labelText: 'Subject'),
                dropdownColor: const Color(0xFF272727),
                items: subjects
                    .map((s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(s.name,
                              style: AppTextStyles.bodyLarge),
                        ))
                    .toList(),
                onChanged: (v) =>
                    setState(() {
                      _subjectId = v;
                      _topicId = null;
                    }),
              ),
              const SizedBox(height: 14),

              // Topic (optional)
              if (_subjectId != null && topics.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _topicId,
                  decoration:
                      const InputDecoration(labelText: 'Topic (optional)'),
                  dropdownColor: const Color(0xFF272727),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('— none —')),
                    ...topics.map((t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(t.name,
                              style: AppTextStyles.bodyLarge),
                        )),
                  ],
                  onChanged: (v) => setState(() => _topicId = v),
                ),
              if (_subjectId != null && topics.isNotEmpty)
                const SizedBox(height: 14),

              // Duration
              DropdownButtonFormField<int>(
                value: _durationMinutes,
                decoration:
                    const InputDecoration(labelText: 'Duration (minutes)'),
                dropdownColor: const Color(0xFF272727),
                items: [10, 15, 20, 25, 30, 45, 60, 90, 120]
                    .map((m) => DropdownMenuItem(
                          value: m,
                          child: Text('$m min',
                              style: AppTextStyles.bodyLarge),
                        ))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _durationMinutes = v ?? 25),
              ),
              const SizedBox(height: 14),

              // Notes
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: _subjectId != null ? _submit : null,
                    child: const Text('Log Session'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

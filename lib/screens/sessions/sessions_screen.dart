import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/revision_session.dart';
import '../../providers/revision_provider.dart';
import '../../providers/subject_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/section_header.dart';
import 'log_session_dialog.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(revisionsProvider);
    final subjects = ref.watch(subjectNotifierProvider);

    // Group by date
    final grouped = <String, List<RevisionSession>>{};
    for (final s in sessions) {
      final key = DateFormat('EEEE, d MMMM y').format(s.date);
      grouped.putIfAbsent(key, () => []).add(s);
    }

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            'Sessions',
            trailing: FilledButton.icon(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const LogSessionDialog(),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Log Session'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${sessions.length} session${sessions.length == 1 ? '' : 's'} recorded',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 24),
          Expanded(
            child: sessions.isEmpty
                ? EmptyState(
                    icon: Icons.list_alt_outlined,
                    title: 'No sessions yet',
                    subtitle:
                        'Log a revision session to start tracking your study time.',
                    action: FilledButton(
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => const LogSessionDialog(),
                      ),
                      child: const Text('Log Session'),
                    ),
                  )
                : ListView(
                    children: grouped.entries.map((entry) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(entry.key,
                                style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5)),
                          ),
                          ...entry.value.map((session) {
                            final subject = subjects
                                .where((s) => s.id == session.subjectId)
                                .firstOrNull;
                            Color dotColor;
                            try {
                              final hex = (subject?.colorHex ?? '#D97706')
                                  .replaceFirst('#', '');
                              dotColor = Color(
                                  int.parse('FF$hex', radix: 16));
                            } catch (_) {
                              dotColor = AppColors.accent;
                            }

                            return _SessionTile(
                              session: session,
                              subjectName: subject?.name ?? 'Unknown',
                              dotColor: dotColor,
                              onDelete: () => ref
                                  .read(revisionNotifierProvider.notifier)
                                  .deleteSession(session.id),
                            );
                          }),
                          const Divider(height: 1),
                        ],
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SessionTile extends StatefulWidget {
  final RevisionSession session;
  final String subjectName;
  final Color dotColor;
  final VoidCallback onDelete;

  const _SessionTile({
    required this.session,
    required this.subjectName,
    required this.dotColor,
    required this.onDelete,
  });

  @override
  State<_SessionTile> createState() => _SessionTileState();
}

class _SessionTileState extends State<_SessionTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgSecondary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: widget.dotColor,
                shape: BoxShape.circle,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.subjectName,
                      style: AppTextStyles.headingSmall),
                  if (widget.session.notes != null &&
                      widget.session.notes!.isNotEmpty)
                    Text(
                      widget.session.notes!,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Text(
              '${widget.session.durationMinutes} min',
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(width: 12),
            Text(
              DateFormat('HH:mm').format(widget.session.date),
              style: AppTextStyles.caption,
            ),
            const SizedBox(width: 8),
            AnimatedOpacity(
              opacity: _hovered ? 1 : 0,
              duration: const Duration(milliseconds: 120),
              child: IconButton(
                icon: const Icon(Icons.delete_outline, size: 16),
                color: AppColors.textMuted,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: widget.onDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

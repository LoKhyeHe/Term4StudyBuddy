import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/topic.dart';

class TopicListTile extends StatefulWidget {
  final Topic topic;
  final int sessionCount;
  final VoidCallback onDelete;

  const TopicListTile({
    super.key,
    required this.topic,
    required this.sessionCount,
    required this.onDelete,
  });

  @override
  State<TopicListTile> createState() => _TopicListTileState();
}

class _TopicListTileState extends State<TopicListTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgSecondary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            AnimatedOpacity(
              opacity: _hovered ? 1 : 0.3,
              duration: const Duration(milliseconds: 120),
              child: const Icon(
                Icons.drag_handle_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(widget.topic.name, style: AppTextStyles.bodyLarge),
            ),
            Text(
              '${widget.sessionCount} session${widget.sessionCount == 1 ? '' : 's'}',
              style: AppTextStyles.caption,
            ),
            const SizedBox(width: 12),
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

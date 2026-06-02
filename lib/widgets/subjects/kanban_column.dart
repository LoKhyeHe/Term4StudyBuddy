import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/subject.dart';
import '../../providers/subject_provider.dart';
import '../../providers/topic_provider.dart';
import 'kanban_card.dart';

class KanbanColumn extends ConsumerStatefulWidget {
  final Subject subject;

  const KanbanColumn({super.key, required this.subject});

  @override
  ConsumerState<KanbanColumn> createState() => _KanbanColumnState();
}

class _KanbanColumnState extends ConsumerState<KanbanColumn> {
  bool _editingTitle = false;
  late TextEditingController _titleController;
  final _addController = TextEditingController();
  bool _addingItem = false;
  final _addFocusNode = FocusNode();

  Color get _color {
    try {
      final hex = widget.subject.colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return AppColors.accent;
    }
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.subject.name);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _addController.dispose();
    _addFocusNode.dispose();
    super.dispose();
  }

  void _submitTitle() {
    final name = _titleController.text.trim();
    if (name.isNotEmpty && name != widget.subject.name) {
      ref.read(subjectNotifierProvider.notifier).updateSubject(
            widget.subject.id,
            name,
            widget.subject.colorHex,
          );
    } else {
      _titleController.text = widget.subject.name;
    }
    setState(() => _editingTitle = false);
  }

  void _submitItem() {
    final text = _addController.text.trim();
    if (text.isNotEmpty) {
      ref.read(topicNotifierProvider.notifier).addTopic(widget.subject.id, text);
      _addController.clear();
    }
    setState(() => _addingItem = false);
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(topicsForSubjectProvider(widget.subject.id));

    return Container(
      width: 272,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.bgDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Column header ──
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: _color,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: _editingTitle
                      ? TextField(
                          controller: _titleController,
                          autofocus: true,
                          style: AppTextStyles.headingSmall,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 4, horizontal: 0),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            fillColor: Colors.transparent,
                          ),
                          onSubmitted: (_) => _submitTitle(),
                          onEditingComplete: _submitTitle,
                        )
                      : GestureDetector(
                          onTap: () =>
                              setState(() => _editingTitle = true),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.text,
                            child: Text(
                              widget.subject.name,
                              style: AppTextStyles.headingSmall,
                            ),
                          ),
                        ),
                ),
                // Item count badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${items.length}',
                    style: AppTextStyles.caption,
                  ),
                ),
                const SizedBox(width: 4),
                // Delete column
                _HoverIconBtn(
                  icon: Icons.delete_outline_rounded,
                  size: 16,
                  onTap: () => ref
                      .read(subjectNotifierProvider.notifier)
                      .deleteSubject(widget.subject.id),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ── Cards list ──
          Expanded(
            child: items.isEmpty && !_addingItem
                ? Center(
                    child: Text(
                      'No items yet',
                      style: AppTextStyles.caption,
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                    itemCount: items.length,
                    buildDefaultDragHandles: false,
                    onReorder: (oldIndex, newIndex) {
                      if (newIndex > oldIndex) newIndex--;
                      ref.read(topicNotifierProvider.notifier).reorder(
                            widget.subject.id,
                            oldIndex,
                            newIndex,
                          );
                    },
                    itemBuilder: (context, i) {
                      final item = items[i];
                      return ReorderableDragStartListener(
                        key: ValueKey(item.id),
                        index: i,
                        child: KanbanCard(
                          item: item,
                          onDelete: () => ref
                              .read(topicNotifierProvider.notifier)
                              .deleteTopic(item.id, widget.subject.id),
                        ),
                      );
                    },
                  ),
          ),

          // ── Add item area ──
          Padding(
            padding: const EdgeInsets.all(10),
            child: _addingItem
                ? Column(
                    children: [
                      TextField(
                        controller: _addController,
                        focusNode: _addFocusNode,
                        autofocus: true,
                        maxLines: 3,
                        minLines: 2,
                        style: AppTextStyles.bodyLarge,
                        decoration: InputDecoration(
                          hintText: 'What did you study?',
                          contentPadding: const EdgeInsets.all(10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                const BorderSide(color: AppColors.bgDivider),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                const BorderSide(color: AppColors.bgDivider),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide:
                                const BorderSide(color: AppColors.accent),
                          ),
                          filled: true,
                          fillColor: AppColors.bgInput,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          FilledButton(
                            onPressed: _submitItem,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Add'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () {
                              _addController.clear();
                              setState(() => _addingItem = false);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    ],
                  )
                : _AddItemButton(
                    onTap: () => setState(() => _addingItem = true),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AddItemButton extends StatefulWidget {
  final VoidCallback onTap;
  const _AddItemButton({required this.onTap});

  @override
  State<_AddItemButton> createState() => _AddItemButtonState();
}

class _AddItemButtonState extends State<_AddItemButton> {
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
          duration: const Duration(milliseconds: 120),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.bgSecondary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.add_rounded,
                  size: 16, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text('Add item', style: AppTextStyles.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoverIconBtn extends StatefulWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _HoverIconBtn(
      {required this.icon, required this.size, required this.onTap});

  @override
  State<_HoverIconBtn> createState() => _HoverIconBtnState();
}

class _HoverIconBtnState extends State<_HoverIconBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedOpacity(
          opacity: _hovered ? 1.0 : 0.4,
          duration: const Duration(milliseconds: 120),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(widget.icon,
                size: widget.size, color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}

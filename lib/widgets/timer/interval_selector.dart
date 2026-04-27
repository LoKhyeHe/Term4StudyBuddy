import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class IntervalSelector extends StatelessWidget {
  final List<int> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final String label;

  const IntervalSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 8),
        Row(
          children: options.map((opt) {
            final isSelected = opt == selected;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _IntervalChip(
                label: '${opt}m',
                isSelected: isSelected,
                onTap: () => onChanged(opt),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _IntervalChip extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _IntervalChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_IntervalChip> createState() => _IntervalChipState();
}

class _IntervalChipState extends State<_IntervalChip> {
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? AppColors.accentSoft
                : _hovered
                    ? AppColors.bgSecondary
                    : AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.isSelected
                  ? AppColors.accent
                  : AppColors.bgDivider,
            ),
          ),
          child: Text(
            widget.label,
            style: widget.isSelected
                ? AppTextStyles.labelAccent
                : AppTextStyles.bodySmall,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class MoodPicker extends StatelessWidget {
  final String? selectedMood;
  final Function(String?) onMoodChanged;

  const MoodPicker({
    Key? key,
    required this.selectedMood,
    required this.onMoodChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final moods = [
      {'emoji': '😊', 'label': 'Happy'},
      {'emoji': '😢', 'label': 'Sad'},
      {'emoji': '😤', 'label': 'Irritated'},
      {'emoji': '😰', 'label': 'Anxious'},
      {'emoji': '⚡', 'label': 'Energetic'},
      {'emoji': '😴', 'label': 'Tired'},
      {'emoji': '😌', 'label': 'Calm'},
      {'emoji': '🤒', 'label': 'Unwell'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How are you feeling?',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 3.w,
          runSpacing: 2.h,
          children: moods
              .map((mood) => _buildMoodOption(
                    context,
                    mood['emoji'] as String,
                    mood['label'] as String,
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildMoodOption(BuildContext context, String emoji, String label) {
    final isSelected = selectedMood == label;

    return GestureDetector(
      onTap: () => onMoodChanged(isSelected ? null : label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 20.w,
        padding: EdgeInsets.symmetric(vertical: 2.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: TextStyle(fontSize: 8.w),
            ),
            SizedBox(height: 1.h),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: isSelected
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

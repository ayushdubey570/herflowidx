import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SymptomTracker extends StatelessWidget {
  final List<String> selectedSymptoms;
  final Function(List<String>) onSymptomsChanged;

  const SymptomTracker({
    Key? key,
    required this.selectedSymptoms,
    required this.onSymptomsChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final symptoms = [
      {'name': 'Cramps', 'icon': 'healing'},
      {'name': 'Headache', 'icon': 'psychology'},
      {'name': 'Bloating', 'icon': 'circle'},
      {'name': 'Mood Changes', 'icon': 'mood'},
      {'name': 'Fatigue', 'icon': 'battery_0_bar'},
      {'name': 'Back Pain', 'icon': 'accessibility'},
      {'name': 'Breast Tenderness', 'icon': 'favorite'},
      {'name': 'Nausea', 'icon': 'sick'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Symptoms',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 2.w),
            Text(
              '(Max 5)',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: symptoms
              .map((symptom) => _buildSymptomChip(
                    context,
                    symptom['name'] as String,
                    symptom['icon'] as String,
                  ))
              .toList(),
        ),
        if (selectedSymptoms.length >= 5)
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Text(
              'Maximum 5 symptoms can be selected',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSymptomChip(
      BuildContext context, String symptom, String iconName) {
    final isSelected = selectedSymptoms.contains(symptom);
    final canSelect = selectedSymptoms.length < 5 || isSelected;

    return GestureDetector(
      onTap: canSelect ? () => _toggleSymptom(symptom) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.primaryColor
                : canSelect
                    ? AppTheme.lightTheme.colorScheme.outline
                    : AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.5),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: iconName,
              size: 4.w,
              color: isSelected
                  ? AppTheme.lightTheme.primaryColor
                  : canSelect
                      ? AppTheme.lightTheme.colorScheme.onSurface
                      : AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.5),
            ),
            SizedBox(width: 1.w),
            Text(
              symptom,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: isSelected
                    ? AppTheme.lightTheme.primaryColor
                    : canSelect
                        ? AppTheme.lightTheme.colorScheme.onSurface
                        : AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.5),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleSymptom(String symptom) {
    List<String> updatedSymptoms = List.from(selectedSymptoms);

    if (updatedSymptoms.contains(symptom)) {
      updatedSymptoms.remove(symptom);
    } else if (updatedSymptoms.length < 5) {
      updatedSymptoms.add(symptom);
    }

    onSymptomsChanged(updatedSymptoms);
  }
}

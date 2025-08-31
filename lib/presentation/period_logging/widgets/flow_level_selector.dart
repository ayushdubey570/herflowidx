import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class FlowLevelSelector extends StatelessWidget {
  final String? selectedFlowLevel;
  final Function(String) onFlowLevelChanged;

  const FlowLevelSelector({
    Key? key,
    required this.selectedFlowLevel,
    required this.onFlowLevelChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final flowLevels = [
      {
        'value': 'spotting',
        'label': 'Spotting',
        'color': const Color(0xFFFFB3BA),
        'description': 'Very light flow'
      },
      {
        'value': 'light',
        'label': 'Light',
        'color': const Color(0xFFFF8A95),
        'description': 'Light flow'
      },
      {
        'value': 'medium',
        'label': 'Medium',
        'color': AppTheme.lightTheme.primaryColor,
        'description': 'Normal flow'
      },
      {
        'value': 'heavy',
        'label': 'Heavy',
        'color': const Color(0xFFB71C1C),
        'description': 'Heavy flow'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Flow Level *',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        ...flowLevels
            .map((level) => _buildFlowLevelOption(
                  context,
                  level['value'] as String,
                  level['label'] as String,
                  level['color'] as Color,
                  level['description'] as String,
                ))
            .toList(),
      ],
    );
  }

  Widget _buildFlowLevelOption(
    BuildContext context,
    String value,
    String label,
    Color color,
    String description,
  ) {
    final isSelected = selectedFlowLevel == value;

    return GestureDetector(
      onTap: () => onFlowLevelChanged(value),
      child: Container(
        margin: EdgeInsets.only(bottom: 1.5.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          border: Border.all(
            color: isSelected ? color : AppTheme.lightTheme.colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 6.w,
              height: 6.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? color
                      : AppTheme.lightTheme.colorScheme.outline,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 3.w,
                        height: 3.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4.w,
                        height: 4.w,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        label,
                        style:
                            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? color
                              : AppTheme.lightTheme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    description,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

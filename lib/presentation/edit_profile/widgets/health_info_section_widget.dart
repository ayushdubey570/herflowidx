import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';
import './profile_form_field_widget.dart';

class HealthInfoSectionWidget extends StatelessWidget {
  final TextEditingController medicationsController;
  final TextEditingController healthConditionsController;
  final VoidCallback onChanged;

  const HealthInfoSectionWidget({
    Key? key,
    required this.medicationsController,
    required this.healthConditionsController,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          children: [
            Icon(
              Icons.medical_information_outlined,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 6.w,
            ),
            SizedBox(width: 2.w),
            Text(
              'Health Information',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            ),
          ],
        ),

        SizedBox(height: 1.h),

        // Description
        Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color:
                AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 4.w,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  'This information helps improve cycle predictions and provides personalized insights. All data remains private and secure.',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 3.h),

        // Medications Field
        ProfileFormFieldWidget(
          controller: medicationsController,
          label: 'Medications (Optional)',
          icon: Icons.medication_outlined,
          hint: 'e.g., Birth control, Supplements (comma separated)',
          maxLines: 2,
          onChanged: (_) => onChanged(),
        ),

        SizedBox(height: 2.h),

        // Health Conditions Field
        ProfileFormFieldWidget(
          controller: healthConditionsController,
          label: 'Health Conditions (Optional)',
          icon: Icons.health_and_safety_outlined,
          hint: 'e.g., PCOS, Endometriosis, Thyroid (comma separated)',
          maxLines: 2,
          onChanged: (_) => onChanged(),
        ),

        SizedBox(height: 2.h),

        // Tips Section
        Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.tertiary
                .withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.tertiary
                  .withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: AppTheme.lightTheme.colorScheme.tertiary,
                    size: 4.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Helpful Tips',
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.tertiary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              _buildTip(
                  'Include dosage for medications (e.g., "Ibuprofen 200mg")'),
              _buildTip('Mention diagnosed conditions that affect your cycle'),
              _buildTip('This helps us provide more accurate predictions'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.5.h, left: 2.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 1.w,
            height: 1.w,
            margin: EdgeInsets.only(top: 1.5.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.tertiary,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              tip,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.tertiary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

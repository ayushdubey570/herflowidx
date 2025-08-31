import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CycleInsightsWidget extends StatelessWidget {
  final Map<String, dynamic> cycleInsights;

  const CycleInsightsWidget({
    Key? key,
    required this.cycleInsights,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final nextPeriodDays = cycleInsights['nextPeriodDays'] as int? ?? 0;
    final confidence = cycleInsights['confidence'] as double? ?? 0.0;
    final averageCycleLength =
        cycleInsights['averageCycleLength'] as int? ?? 28;
    final currentCycleDay = cycleInsights['currentCycleDay'] as int? ?? 1;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CustomIconWidget(
                iconName: 'insights',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
              SizedBox(width: 2.w),
              Text(
                'Cycle Insights',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
            ],
          ),

          SizedBox(height: 3.h),

          // Next period prediction
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: CustomIconWidget(
                    iconName: 'calendar_today',
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nextPeriodDays > 0
                            ? 'Next period in $nextPeriodDays days'
                            : nextPeriodDays == 0
                                ? 'Period expected today'
                                : 'Period is ${nextPeriodDays.abs()} days late',
                        style:
                            AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Row(
                        children: [
                          Text(
                            'Confidence: ',
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                          Container(
                            width: 15.w,
                            height: 0.5.h,
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.outline
                                  .withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: confidence,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: confidence > 0.7
                                      ? AppTheme.lightTheme.colorScheme.tertiary
                                      : confidence > 0.4
                                          ? AppTheme
                                              .lightTheme.colorScheme.secondary
                                          : AppTheme
                                              .lightTheme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            '${(confidence * 100).toInt()}%',
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurface
                                  .withValues(alpha: 0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 2.h),

          // Cycle statistics
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: 'loop',
                  title: 'Cycle Day',
                  value: '$currentCycleDay',
                  subtitle: 'of $averageCycleLength avg',
                  color: AppTheme.lightTheme.colorScheme.secondary,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: _buildStatCard(
                  icon: 'timeline',
                  title: 'Avg Length',
                  value: '$averageCycleLength',
                  subtitle: 'days',
                  color: AppTheme.lightTheme.colorScheme.tertiary,
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Current phase indicator
          _buildCurrentPhase(),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: icon,
                color: color,
                size: 18,
              ),
              SizedBox(width: 2.w),
              Text(
                title,
                style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentPhase() {
    final currentCycleDay = cycleInsights['currentCycleDay'] as int? ?? 1;
    final averageCycleLength =
        cycleInsights['averageCycleLength'] as int? ?? 28;

    String phase;
    Color phaseColor;
    String phaseDescription;

    if (currentCycleDay <= 5) {
      phase = 'Menstrual Phase';
      phaseColor = AppTheme.lightTheme.colorScheme.primary;
      phaseDescription = 'Your period is here. Focus on rest and self-care.';
    } else if (currentCycleDay <= 13) {
      phase = 'Follicular Phase';
      phaseColor = AppTheme.lightTheme.colorScheme.secondary;
      phaseDescription = 'Energy levels rising. Great time for new activities.';
    } else if (currentCycleDay <= 16) {
      phase = 'Ovulation Phase';
      phaseColor = AppTheme.lightTheme.colorScheme.tertiary;
      phaseDescription =
          'Peak fertility window. You might feel most energetic.';
    } else {
      phase = 'Luteal Phase';
      phaseColor =
          AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.8);
      phaseDescription = 'Prepare for your next cycle. Listen to your body.';
    }

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: phaseColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: phaseColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(1.5.w),
                decoration: BoxDecoration(
                  color: phaseColor,
                  shape: BoxShape.circle,
                ),
                child: CustomIconWidget(
                  iconName: 'favorite',
                  color: Colors.white,
                  size: 16,
                ),
              ),
              SizedBox(width: 3.w),
              Text(
                phase,
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: phaseColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            phaseDescription,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

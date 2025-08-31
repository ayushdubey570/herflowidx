import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class CycleProgressWidget extends StatelessWidget {
  final int currentDay;
  final int cycleLength;
  final String cyclePhase;
  final double progressValue;

  const CycleProgressWidget({
    Key? key,
    required this.currentDay,
    required this.cycleLength,
    required this.cyclePhase,
    required this.progressValue,
  }) : super(key: key);

  Color _getPhaseColor() {
    switch (cyclePhase.toLowerCase()) {
      case 'period':
        return AppTheme.lightTheme.colorScheme.primary;
      case 'fertile':
        return AppTheme.lightTheme.colorScheme.secondary;
      case 'ovulation':
        return AppTheme.lightTheme.colorScheme.tertiary;
      default:
        return AppTheme.lightTheme.colorScheme.outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 35.w,
            height: 35.w,
            child: CircularProgressIndicator(
              value: progressValue,
              strokeWidth: 6,
              backgroundColor: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(_getPhaseColor()),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Day',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontSize: 10.sp,
                    ),
              ),
              Text(
                '$currentDay',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: _getPhaseColor(),
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                    ),
              ),
              Text(
                'of $cycleLength',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontSize: 9.sp,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

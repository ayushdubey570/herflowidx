import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class GreetingHeaderWidget extends StatelessWidget {
  final String userName;
  final String cyclePhase;

  const GreetingHeaderWidget({
    Key? key,
    required this.userName,
    required this.cyclePhase,
  }) : super(key: key);

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  String _getPhaseMessage() {
    switch (cyclePhase.toLowerCase()) {
      case 'period':
        return 'Take care of yourself today';
      case 'fertile':
        return 'You\'re in your fertile window';
      case 'ovulation':
        return 'Ovulation day is here';
      case 'luteal':
        return 'In your luteal phase';
      default:
        return 'Track your cycle today';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_getGreeting()}, $userName',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 16.sp,
                ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            _getPhaseMessage(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  fontSize: 12.sp,
                ),
          ),
        ],
      ),
    );
  }
}

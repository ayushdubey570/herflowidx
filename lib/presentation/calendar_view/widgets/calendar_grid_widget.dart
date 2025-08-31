import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class CalendarGridWidget extends StatelessWidget {
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final Function(DateTime, DateTime) onDaySelected;
  final Function(DateTime) onPageChanged;
  final List<Map<String, dynamic>> cycleData;
  final CalendarFormat calendarFormat;

  const CalendarGridWidget({
    Key? key,
    required this.focusedDay,
    this.selectedDay,
    required this.onDaySelected,
    required this.onPageChanged,
    required this.cycleData,
    required this.calendarFormat,
  }) : super(key: key);

  Color _getDayColor(DateTime day) {
    final dayData = cycleData.firstWhere(
      (data) => isSameDay(DateTime.parse(data['date']), day),
      orElse: () => {},
    );

    if (dayData.isEmpty) return Colors.transparent;

    switch (dayData['type']) {
      case 'period':
        return AppTheme.lightTheme.colorScheme.primary;
      case 'fertile':
        return AppTheme.lightTheme.colorScheme.secondary;
      case 'ovulation':
        return AppTheme.lightTheme.colorScheme.tertiary;
      default:
        return Colors.transparent;
    }
  }

  double _getDayIntensity(DateTime day) {
    final dayData = cycleData.firstWhere(
      (data) => isSameDay(DateTime.parse(data['date']), day),
      orElse: () => {},
    );

    if (dayData.isEmpty) return 0.0;

    switch (dayData['flow']) {
      case 'Light':
        return 0.3;
      case 'Medium':
        return 0.6;
      case 'Heavy':
        return 1.0;
      case 'Spotting':
        return 0.2;
      default:
        return 0.5;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TableCalendar<Map<String, dynamic>>(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: focusedDay,
        selectedDayPredicate: (day) => isSameDay(selectedDay, day),
        calendarFormat: calendarFormat,
        onDaySelected: onDaySelected,
        onPageChanged: onPageChanged,
        startingDayOfWeek: StartingDayOfWeek.sunday,
        headerVisible: false,
        daysOfWeekHeight: 6.h,
        rowHeight: 8.h,
        calendarStyle: CalendarStyle(
          outsideDaysVisible: true,
          weekendTextStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ) ?? const TextStyle(),
          holidayTextStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.primary,
          ) ?? const TextStyle(),
          defaultTextStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ) ?? const TextStyle(),
          outsideTextStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface
                .withValues(alpha: 0.4),
          ) ?? const TextStyle(),
          selectedTextStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ) ?? const TextStyle(),
          todayTextStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ) ?? const TextStyle(),
          selectedDecoration: BoxDecoration(
            color:
                AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8),
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          defaultDecoration: const BoxDecoration(
            shape: BoxShape.circle,
          ),
          weekendDecoration: const BoxDecoration(
            shape: BoxShape.circle,
          ),
          outsideDecoration: const BoxDecoration(
            shape: BoxShape.circle,
          ),
          markerDecoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.secondary,
            shape: BoxShape.circle,
          ),
          markersMaxCount: 1,
          canMarkersOverflow: false,
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ) ?? const TextStyle(),
          weekendStyle: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ) ?? const TextStyle(),
        ),
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, focusedDay) {
            return _buildDayCell(day, false, false);
          },
          selectedBuilder: (context, day, focusedDay) {
            return _buildDayCell(day, true, false);
          },
          todayBuilder: (context, day, focusedDay) {
            return _buildDayCell(day, false, true);
          },
          outsideBuilder: (context, day, focusedDay) {
            return _buildDayCell(day, false, false, isOutside: true);
          },
        ),
      ),
    );
  }

  Widget _buildDayCell(DateTime day, bool isSelected, bool isToday,
      {bool isOutside = false}) {
    final dayColor = _getDayColor(day);
    final intensity = _getDayIntensity(day);
    final hasData = dayColor != Colors.transparent;

    return Container(
      margin: EdgeInsets.all(0.5.w),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected
            ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8)
            : isToday
                ? AppTheme.lightTheme.colorScheme.primaryContainer
                : hasData
                    ? dayColor.withValues(alpha: intensity)
                    : Colors.transparent,
        border: hasData && !isSelected
            ? Border.all(
                color: dayColor,
                width: 2,
              )
            : null,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: isSelected
                    ? Colors.white
                    : isToday
                        ? AppTheme.lightTheme.colorScheme.primary
                        : isOutside
                            ? AppTheme.lightTheme.colorScheme.onSurface
                                .withValues(alpha: 0.4)
                            : AppTheme.lightTheme.colorScheme.onSurface,
                fontWeight:
                    isSelected || isToday ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            if (hasData && !isSelected)
              Container(
                width: 1.w,
                height: 1.w,
                decoration: BoxDecoration(
                  color: dayColor,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
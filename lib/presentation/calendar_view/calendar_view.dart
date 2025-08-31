import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/app_export.dart';
import './widgets/calendar_grid_widget.dart';
import './widgets/calendar_header_widget.dart';
import './widgets/cycle_insights_widget.dart';
import './widgets/period_logging_bottom_sheet.dart';

class CalendarView extends StatefulWidget {
  const CalendarView({Key? key}) : super(key: key);

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  // Mock cycle data
  final List<Map<String, dynamic>> _cycleData = [
    {
      "date": "2025-08-25",
      "type": "period",
      "flow": "Medium",
      "mood": "😢",
      "symptoms": ["Cramps", "Fatigue"],
      "notes": "First day of cycle"
    },
    {
      "date": "2025-08-26",
      "type": "period",
      "flow": "Heavy",
      "mood": "😴",
      "symptoms": ["Cramps", "Headache", "Bloating"],
      "notes": "Heavy flow day"
    },
    {
      "date": "2025-08-27",
      "type": "period",
      "flow": "Medium",
      "mood": "😊",
      "symptoms": ["Mood Swings"],
      "notes": ""
    },
    {
      "date": "2025-08-28",
      "type": "period",
      "flow": "Light",
      "mood": "😊",
      "symptoms": [],
      "notes": "Feeling better"
    },
    {
      "date": "2025-08-29",
      "type": "period",
      "flow": "Spotting",
      "mood": "💪",
      "symptoms": [],
      "notes": "Last day"
    },
    {
      "date": "2025-09-08",
      "type": "fertile",
      "mood": "😊",
      "symptoms": [],
      "notes": "Fertile window begins"
    },
    {
      "date": "2025-09-09",
      "type": "fertile",
      "mood": "🤗",
      "symptoms": [],
      "notes": ""
    },
    {
      "date": "2025-09-10",
      "type": "fertile",
      "mood": "😊",
      "symptoms": [],
      "notes": ""
    },
    {
      "date": "2025-09-11",
      "type": "ovulation",
      "mood": "💪",
      "symptoms": ["Breast Tenderness"],
      "notes": "Ovulation day"
    },
    {
      "date": "2025-09-12",
      "type": "fertile",
      "mood": "😊",
      "symptoms": [],
      "notes": ""
    },
    {
      "date": "2025-09-13",
      "type": "fertile",
      "mood": "😊",
      "symptoms": [],
      "notes": "End of fertile window"
    },
  ];

  // Mock cycle insights
  final Map<String, dynamic> _cycleInsights = {
    "nextPeriodDays": 22,
    "confidence": 0.85,
    "averageCycleLength": 28,
    "currentCycleDay": 7,
    "averagePeriodLength": 5,
    "lastPeriodDate": "2025-08-25",
  };

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Custom header
            CalendarHeaderWidget(
              currentMonth: _focusedDay,
              onPreviousMonth: _previousMonth,
              onNextMonth: _nextMonth,
              onTodayPressed: _goToToday,
            ),

            // Calendar grid
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 2.h),

                    // Calendar
                    CalendarGridWidget(
                      focusedDay: _focusedDay,
                      selectedDay: _selectedDay,
                      onDaySelected: _onDaySelected,
                      onPageChanged: _onPageChanged,
                      cycleData: _cycleData,
                      calendarFormat: _calendarFormat,
                    ),

                    SizedBox(height: 2.h),

                    // Cycle insights
                    CycleInsightsWidget(
                      cycleInsights: _cycleInsights,
                    ),

                    SizedBox(height: 2.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom navigation placeholder
      bottomNavigationBar: _buildBottomNavigation(),

      // Floating action button for quick logging
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showQuickLogging(DateTime.now()),
        child: CustomIconWidget(
          iconName: 'add',
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      height: 10.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem('home', 'Home', false, () {
            Navigator.pushNamed(context, '/home-dashboard');
          }),
          _buildNavItem('calendar_today', 'Calendar', true, () {}),
          _buildNavItem('insights', 'Insights', false, () {
            Navigator.pushNamed(context, '/cycle-insights');
          }),
          _buildNavItem('settings', 'Settings', false, () {}),
        ],
      ),
    );
  }

  Widget _buildNavItem(
      String iconName, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 1.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: isActive
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.6),
              size: 24,
            ),
            SizedBox(height: 0.5.h),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: isActive
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.6),
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
      });

      // Show logging bottom sheet
      _showQuickLogging(selectedDay);
    }
  }

  void _onPageChanged(DateTime focusedDay) {
    setState(() {
      _focusedDay = focusedDay;
    });
  }

  void _previousMonth() {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 1);
    });
  }

  void _goToToday() {
    final today = DateTime.now();
    setState(() {
      _focusedDay = today;
      _selectedDay = today;
    });
  }

  void _showQuickLogging(DateTime selectedDate) {
    // Find existing data for the selected date
    final existingData = _cycleData.firstWhere(
      (data) => isSameDay(DateTime.parse(data['date']), selectedDate),
      orElse: () => {},
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.8,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) => PeriodLoggingBottomSheet(
            selectedDate: selectedDate,
            existingData: existingData.isNotEmpty ? existingData : null,
            onSave: _saveCycleData,
          ),
        ),
      ),
    );
  }

  void _saveCycleData(Map<String, dynamic> data) {
    setState(() {
      // Remove existing data for the date
      _cycleData.removeWhere((item) => isSameDay(
          DateTime.parse(item['date']), DateTime.parse(data['date'])));

      // Add new data
      _cycleData.add(data);

      // Sort by date
      _cycleData.sort((a, b) =>
          DateTime.parse(a['date']).compareTo(DateTime.parse(b['date'])));
    });

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Entry saved successfully!',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

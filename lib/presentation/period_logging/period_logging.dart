import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/date_selector.dart';
import './widgets/flow_level_selector.dart';
import './widgets/mood_picker.dart';
import './widgets/notes_input.dart';
import './widgets/symptom_tracker.dart';

class PeriodLogging extends StatefulWidget {
  const PeriodLogging({Key? key}) : super(key: key);

  @override
  State<PeriodLogging> createState() => _PeriodLoggingState();
}

class _PeriodLoggingState extends State<PeriodLogging> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedFlowLevel;
  List<String> _selectedSymptoms = [];
  String? _selectedMood;
  String _notes = '';
  bool _isLoading = false;

  // Mock existing period data for validation
  final List<Map<String, dynamic>> _existingPeriodData = [
    {
      "id": 1,
      "date": DateTime.now().subtract(const Duration(days: 28)),
      "flowLevel": "medium",
      "symptoms": ["cramps", "headache"],
      "mood": "Tired",
      "notes": "First day of cycle, feeling a bit tired but manageable."
    },
    {
      "id": 2,
      "date": DateTime.now().subtract(const Duration(days: 27)),
      "flowLevel": "heavy",
      "symptoms": ["cramps", "bloating", "back pain"],
      "mood": "Irritated",
      "notes": "Heavy flow day, need to rest more."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    SizedBox(height: 3.h),
                    DateSelector(
                      selectedDate: _selectedDate,
                      onDateChanged: _onDateChanged,
                    ),
                    SizedBox(height: 3.h),
                    FlowLevelSelector(
                      selectedFlowLevel: _selectedFlowLevel,
                      onFlowLevelChanged: _onFlowLevelChanged,
                    ),
                    SizedBox(height: 3.h),
                    SymptomTracker(
                      selectedSymptoms: _selectedSymptoms,
                      onSymptomsChanged: _onSymptomsChanged,
                    ),
                    SizedBox(height: 3.h),
                    MoodPicker(
                      selectedMood: _selectedMood,
                      onMoodChanged: _onMoodChanged,
                    ),
                    SizedBox(height: 3.h),
                    NotesInput(
                      notes: _notes,
                      onNotesChanged: _onNotesChanged,
                    ),
                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
            _buildBottomActions(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: CustomIconWidget(
          iconName: 'close',
          size: 6.w,
          color: AppTheme.lightTheme.colorScheme.onSurface,
        ),
      ),
      title: Text(
        'Log Period',
        style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
      actions: [
        TextButton(
          onPressed: _canSave() ? _savePeriodData : null,
          child: Text(
            'Save',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              color: _canSave()
                  ? AppTheme.lightTheme.primaryColor
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(width: 2.w),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'favorite',
            size: 8.w,
            color: AppTheme.lightTheme.primaryColor,
          ),
          SizedBox(height: 1.h),
          Text(
            'Track Your Period',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.primaryColor,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            'Log your flow level and symptoms to track your cycle patterns',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 3.h),
                side: BorderSide(
                  color: AppTheme.lightTheme.colorScheme.outline,
                ),
              ),
              child: Text(
                'Cancel',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: 4.w),
          Expanded(
            child: ElevatedButton(
              onPressed: _canSave() ? _savePeriodData : null,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 3.h),
                backgroundColor: _canSave()
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              child: _isLoading
                  ? SizedBox(
                      width: 5.w,
                      height: 5.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : Text(
                      'Save Entry',
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _onDateChanged(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
    _checkForExistingData();
  }

  void _onFlowLevelChanged(String flowLevel) {
    setState(() {
      _selectedFlowLevel = flowLevel;
    });
  }

  void _onSymptomsChanged(List<String> symptoms) {
    setState(() {
      _selectedSymptoms = symptoms;
    });
  }

  void _onMoodChanged(String? mood) {
    setState(() {
      _selectedMood = mood;
    });
  }

  void _onNotesChanged(String notes) {
    setState(() {
      _notes = notes;
    });
  }

  bool _canSave() {
    return _selectedFlowLevel != null && !_isLoading;
  }

  void _checkForExistingData() {
    // Check if there's existing data for the selected date
    final existingEntry = _existingPeriodData.where((entry) {
      final entryDate = entry['date'] as DateTime;
      return entryDate.year == _selectedDate.year &&
          entryDate.month == _selectedDate.month &&
          entryDate.day == _selectedDate.day;
    }).firstOrNull;

    if (existingEntry != null) {
      _showExistingDataDialog();
    }
  }

  void _showExistingDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Existing Entry Found',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'You already have a period entry for this date. Would you like to update it?',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Continue with current entry to update
            },
            child: Text(
              'Update',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                color: AppTheme.lightTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _savePeriodData() async {
    if (!_canSave()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate saving to local database
      await Future.delayed(const Duration(milliseconds: 1500));

      // Create new period entry
      final newEntry = {
        "id": DateTime.now().millisecondsSinceEpoch,
        "date": _selectedDate,
        "flowLevel": _selectedFlowLevel,
        "symptoms": _selectedSymptoms,
        "mood": _selectedMood,
        "notes": _notes,
        "createdAt": DateTime.now(),
      };

      // Provide haptic feedback
      HapticFeedback.lightImpact();

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Period entry saved successfully!',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            backgroundColor: AppTheme.lightTheme.primaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            action: SnackBarAction(
              label: 'View',
              textColor: Colors.white,
              onPressed: () {
                Navigator.pushNamed(context, '/calendar-view');
              },
            ),
          ),
        );

        // Navigate back to previous screen
        Navigator.pop(context, newEntry);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to save entry. Please try again.',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

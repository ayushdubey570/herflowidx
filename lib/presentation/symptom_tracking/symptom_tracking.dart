import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/mood_selector_widget.dart';
import './widgets/notes_input_widget.dart';
import './widgets/progress_indicator_widget.dart';
import './widgets/symptom_category_widget.dart';

class SymptomTracking extends StatefulWidget {
  const SymptomTracking({super.key});

  @override
  State<SymptomTracking> createState() => _SymptomTrackingState();
}

class _SymptomTrackingState extends State<SymptomTracking> {
  DateTime _selectedDate = DateTime.now();
  String _selectedMood = '';
  double _moodIntensity = 3.0;
  String _notes = '';
  bool _isSaving = false;

  final Map<String, bool> _selectedSymptoms = {};
  final Map<String, double> _symptomSeverity = {};
  final int _maxSymptomSelections = 5;

  // Mock symptom data organized by categories
  final Map<String, List<String>> _symptomCategories = {
    'Physical': [
      'Cramps',
      'Headache',
      'Bloating',
      'Fatigue',
      'Breast tenderness',
      'Back pain',
      'Nausea',
      'Dizziness',
    ],
    'Emotional': [
      'Mood swings',
      'Anxiety',
      'Depression',
      'Irritability',
      'Stress',
      'Emotional sensitivity',
      'Feeling overwhelmed',
    ],
    'Other': [
      'Sleep issues',
      'Appetite changes',
      'Skin changes',
      'Food cravings',
      'Concentration issues',
      'Energy changes',
      'Hot flashes',
    ],
  };

  @override
  void initState() {
    super.initState();
    _initializeSymptomMaps();
  }

  void _initializeSymptomMaps() {
    for (final symptoms in _symptomCategories.values) {
      for (final symptom in symptoms) {
        _selectedSymptoms[symptom] = false;
        _symptomSeverity[symptom] = 1.0;
      }
    }
  }

  void _onSymptomToggle(String symptom, bool isSelected) {
    setState(() {
      _selectedSymptoms[symptom] = isSelected;
      if (!isSelected) {
        _symptomSeverity[symptom] = 1.0;
      }
    });

    // Haptic feedback for selection
    HapticFeedback.lightImpact();
  }

  void _onSeverityChange(String symptom, double severity) {
    setState(() {
      _symptomSeverity[symptom] = severity;
    });
  }

  void _onMoodSelect(String mood) {
    setState(() {
      _selectedMood = mood;
      if (mood.isEmpty) {
        _moodIntensity = 3.0;
      }
    });

    HapticFeedback.lightImpact();
  }

  void _onIntensityChange(double intensity) {
    setState(() {
      _moodIntensity = intensity;
    });
  }

  void _onNotesChange(String notes) {
    setState(() {
      _notes = notes;
    });
  }

  int _getCompletedSteps() {
    int steps = 0;

    // Check if any symptoms are selected
    if (_selectedSymptoms.values.any((selected) => selected)) {
      steps++;
    }

    // Check if mood is selected
    if (_selectedMood.isNotEmpty) {
      steps++;
    }

    // Check if notes are added (optional but counts as progress)
    if (_notes.trim().isNotEmpty) {
      steps++;
    }

    return steps;
  }

  Future<void> _saveSymptomData() async {
    setState(() {
      _isSaving = true;
    });

    // Simulate saving to local database
    await Future.delayed(const Duration(milliseconds: 1500));

    // Create symptom data structure
    final selectedSymptomsData = <Map<String, dynamic>>[];
    for (final entry in _selectedSymptoms.entries) {
      if (entry.value) {
        selectedSymptomsData.add({
          'symptom': entry.key,
          'severity': _symptomSeverity[entry.key],
        });
      }
    }

    final symptomEntry = {
      'date': _selectedDate.toIso8601String(),
      'mood': _selectedMood,
      'mood_intensity': _moodIntensity,
      'symptoms': selectedSymptomsData,
      'notes': _notes.trim(),
      'created_at': DateTime.now().toIso8601String(),
    };

    // Show success feedback
    HapticFeedback.mediumImpact();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Symptom data saved successfully!',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
            ),
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }

    setState(() {
      _isSaving = false;
    });

    // Navigate back or to next screen
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home-dashboard');
    }
  }

  void _showDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: AppTheme.lightTheme.colorScheme,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedSteps = _getCompletedSteps();
    final totalSteps = 3;
    final selectedCount =
        _selectedSymptoms.values.where((selected) => selected).length;

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: 1,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        title: Column(
          children: [
            Text(
              'Symptom Tracking',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            GestureDetector(
              onTap: _showDatePicker,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 1.w),
                  CustomIconWidget(
                    iconName: 'keyboard_arrow_down',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          if (selectedCount > 0)
            Container(
              margin: EdgeInsets.only(right: 4.w),
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: selectedCount >= _maxSymptomSelections
                    ? AppTheme.lightTheme.colorScheme.error
                        .withValues(alpha: 0.1)
                    : AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$selectedCount/$_maxSymptomSelections',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: selectedCount >= _maxSymptomSelections
                      ? AppTheme.lightTheme.colorScheme.error
                      : AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress Indicator
          ProgressIndicatorWidget(
            currentStep: completedSteps,
            totalSteps: totalSteps,
            stepLabels: ['Symptoms', 'Mood', 'Notes'],
          ),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 1.h),

                  // Mood Selector
                  MoodSelectorWidget(
                    selectedMood: _selectedMood,
                    moodIntensity: _moodIntensity,
                    onMoodSelect: _onMoodSelect,
                    onIntensityChange: _onIntensityChange,
                  ),

                  // Symptom Categories
                  ..._symptomCategories.entries.map((entry) {
                    return SymptomCategoryWidget(
                      categoryTitle: entry.key,
                      symptoms: entry.value,
                      selectedSymptoms: _selectedSymptoms,
                      symptomSeverity: _symptomSeverity,
                      onSymptomToggle: _onSymptomToggle,
                      onSeverityChange: _onSeverityChange,
                      maxSelections: _maxSymptomSelections,
                    );
                  }).toList(),

                  // Notes Input
                  NotesInputWidget(
                    notes: _notes,
                    onNotesChange: _onNotesChange,
                  ),

                  SizedBox(height: 10.h),
                ],
              ),
            ),
          ),
        ],
      ),

      // Save Button
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color:
                  AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 6.h,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveSymptomData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                disabledBackgroundColor: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
              ),
              child: _isSaving
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          'Saving...',
                          style: AppTheme.lightTheme.textTheme.titleSmall
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'save',
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Save & Continue',
                          style: AppTheme.lightTheme.textTheme.titleSmall
                              ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

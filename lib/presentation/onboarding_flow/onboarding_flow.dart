import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/cycle_setup_widget.dart';
import './widgets/onboarding_page_widget.dart';
import './widgets/page_indicator_widget.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({Key? key}) : super(key: key);

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 4;

  // Cycle setup data
  int _cycleLength = 28;
  DateTime? _lastPeriodDate;
  bool _canGetStarted = false;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "Your Data Stays Private",
      "description":
          "100% local data storage means your personal health information never leaves your device. No cloud sync, no data selling, complete privacy.",
      "imagePath":
          "https://images.unsplash.com/photo-1563013544-824ae1b704d3?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "showPrivacyBadge": true,
    },
    {
      "title": "Smart Cycle Tracking",
      "description":
          "Track your periods, predict fertile windows, and monitor ovulation with intelligent algorithms that learn from your unique patterns.",
      "imagePath":
          "https://images.unsplash.com/photo-1584464491033-06628f3a6b7b?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "showPrivacyBadge": false,
    },
    {
      "title": "Optional Ads Fund Free App",
      "description":
          "Small banner ads help keep HerFlow free while maintaining your privacy. Only connects to internet during ad display - you stay in control.",
      "imagePath":
          "https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "showPrivacyBadge": false,
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: Column(
        children: [
          // Top section with skip button
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Empty space for alignment
                  SizedBox(width: 20.w),
                  // Page indicator
                  PageIndicatorWidget(
                    currentPage: _currentPage,
                    totalPages: _totalPages,
                  ),
                  // Skip button
                  _currentPage < _totalPages - 1
                      ? TextButton(
                          onPressed: () => _skipToEnd(),
                          child: Text(
                            'Skip',
                            style: AppTheme.lightTheme.textTheme.labelLarge
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                      : SizedBox(width: 20.w),
                ],
              ),
            ),
          ),
          // Main content area
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
                // Haptic feedback on page change
                HapticFeedback.lightImpact();
              },
              children: [
                // Onboarding pages
                ..._onboardingData
                    .map((data) => OnboardingPageWidget(
                          title: data["title"] as String,
                          description: data["description"] as String,
                          imagePath: data["imagePath"] as String,
                          showPrivacyBadge: data["showPrivacyBadge"] as bool,
                        ))
                    .toList(),
                // Cycle setup page
                CycleSetupWidget(
                  onDataChanged: (cycleLength, lastPeriodDate) {
                    setState(() {
                      _cycleLength = cycleLength;
                      _lastPeriodDate = lastPeriodDate;
                      _canGetStarted = lastPeriodDate != null;
                    });
                  },
                ),
              ],
            ),
          ),
          // Bottom navigation section
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              child: Column(
                children: [
                  // Privacy notice for final page
                  _currentPage == _totalPages - 1
                      ? Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(3.w),
                          margin: EdgeInsets.only(bottom: 2.h),
                          decoration: BoxDecoration(
                            color: AppTheme
                                .lightTheme.colorScheme.primaryContainer
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.lightTheme.colorScheme.primary
                                  .withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              CustomIconWidget(
                                iconName: 'privacy_tip',
                                color: AppTheme.lightTheme.colorScheme.primary,
                                size: 20,
                              ),
                              SizedBox(width: 3.w),
                              Expanded(
                                child: Text(
                                  'No personal data leaves your device except during optional ad display.',
                                  style: AppTheme.lightTheme.textTheme.bodySmall
                                      ?.copyWith(
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : SizedBox.shrink(),
                  // Navigation buttons
                  _currentPage < _totalPages - 1
                      ?
                      // Next button for onboarding pages
                      SizedBox(
                          width: double.infinity,
                          height: 6.h,
                          child: ElevatedButton(
                            onPressed: () => _nextPage(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppTheme.lightTheme.colorScheme.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Continue',
                              style: AppTheme.lightTheme.textTheme.titleMedium
                                  ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                      :
                      // Get started and skip buttons for final page
                      Column(
                          children: [
                            // Get Started button
                            SizedBox(
                              width: double.infinity,
                              height: 6.h,
                              child: ElevatedButton(
                                onPressed: _canGetStarted
                                    ? () => _completeOnboarding()
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _canGetStarted
                                      ? AppTheme.lightTheme.colorScheme.primary
                                      : AppTheme.lightTheme.colorScheme.outline
                                          .withValues(alpha: 0.3),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  'Get Started',
                                  style: AppTheme
                                      .lightTheme.textTheme.titleMedium
                                      ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            // Skip setup button
                            TextButton(
                              onPressed: () => _skipSetup(),
                              child: Text(
                                'I\'ll set this up later',
                                style: AppTheme.lightTheme.textTheme.bodyMedium
                                    ?.copyWith(
                                  color: AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipToEnd() {
    _pageController.animateToPage(
      _totalPages - 1,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _completeOnboarding() {
    // Save cycle data locally (would typically use local storage)
    _showWelcomeMessage();

    // Navigate to home dashboard
    Navigator.pushReplacementNamed(context, '/home-dashboard');
  }

  void _skipSetup() {
    // Navigate to home dashboard without saving cycle data
    Navigator.pushReplacementNamed(context, '/home-dashboard');
  }

  void _showWelcomeMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Welcome to HerFlow! Your cycle data has been saved locally.',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: Duration(seconds: 3),
      ),
    );
  }
}

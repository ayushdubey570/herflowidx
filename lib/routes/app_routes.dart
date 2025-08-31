import 'package:flutter/material.dart';
import '../presentation/cycle_insights/cycle_insights.dart';
import '../presentation/home_dashboard/home_dashboard.dart';
import '../presentation/period_logging/period_logging.dart';
import '../presentation/calendar_view/calendar_view.dart';
import '../presentation/onboarding_flow/onboarding_flow.dart';
import '../presentation/symptom_tracking/symptom_tracking.dart';
import '../presentation/settings/settings_screen.dart';
import '../presentation/edit_profile/edit_profile.dart';
import '../presentation/notification_settings/notification_settings.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String cycleInsights = '/cycle-insights';
  static const String homeDashboard = '/home-dashboard';
  static const String periodLogging = '/period-logging';
  static const String calendarView = '/calendar-view';
  static const String onboardingFlow = '/onboarding-flow';
  static const String symptomTracking = '/symptom-tracking';
  static const String settings = '/settings';
  static const String editProfile = '/edit-profile';
  static const String notificationSettings = '/notification-settings';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const OnboardingFlow(),
    cycleInsights: (context) => const CycleInsights(),
    homeDashboard: (context) => const HomeDashboard(),
    periodLogging: (context) => const PeriodLogging(),
    calendarView: (context) => const CalendarView(),
    onboardingFlow: (context) => const OnboardingFlow(),
    symptomTracking: (context) => const SymptomTracking(),
    settings: (context) => const SettingsScreen(),
    editProfile: (context) => const EditProfile(),
    notificationSettings: (context) => const NotificationSettings(),
    // TODO: Add your other routes here
  };
}

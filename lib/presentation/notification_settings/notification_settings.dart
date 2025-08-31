import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/user_data_service.dart';
import '../../theme/app_theme.dart';
import './widgets/notification_category_widget.dart';
import './widgets/notification_toggle_widget.dart';
import './widgets/quiet_hours_widget.dart';

class NotificationSettings extends StatefulWidget {
  const NotificationSettings({Key? key}) : super(key: key);

  @override
  State<NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;

  UserProfile? _userProfile;
  Map<String, bool> _notificationSettings = {};
  bool _isLoading = true;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _loadSettings();
    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    await NotificationService.instance.initialize();
    final hasPermission =
        await NotificationService.instance.requestPermissions();
    final profile = await UserDataService.instance.getUserProfile();

    setState(() {
      _userProfile = profile;
      _notificationSettings = Map.from(profile.notificationPreferences);
      _hasPermission = hasPermission;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Notification Settings',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 20,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showNotificationInfo,
            icon: Icon(
              Icons.info_outline,
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            )
          : !_hasPermission
              ? _buildPermissionRequest()
              : SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Permission Status
                      Container(
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.notifications_active,
                              color: AppTheme.lightTheme.colorScheme.primary,
                              size: 6.w,
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Notifications Enabled',
                                    style: AppTheme
                                        .lightTheme.textTheme.titleSmall
                                        ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme
                                          .lightTheme.colorScheme.primary,
                                    ),
                                  ),
                                  Text(
                                    'You\'ll receive personalized reminders and insights',
                                    style: AppTheme
                                        .lightTheme.textTheme.bodySmall
                                        ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate(controller: _fadeController)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.3, end: 0, duration: 600.ms),

                      SizedBox(height: 4.h),

                      // Period Reminders
                      NotificationCategoryWidget(
                        title: 'Period Reminders',
                        description: 'Stay prepared with advance notifications',
                        icon: Icons.water_drop_outlined,
                        color: AppTheme.lightTheme.colorScheme.primary,
                        children: [
                          NotificationToggleWidget(
                            title: 'Period Starting Soon',
                            subtitle: '2 days before your expected period',
                            value: _notificationSettings['period_reminder'] ??
                                false,
                            onChanged: (value) =>
                                _updateSetting('period_reminder', value),
                          ),
                          NotificationToggleWidget(
                            title: 'Period Ending Reminder',
                            subtitle: 'Reminder when period is about to end',
                            value:
                                _notificationSettings['period_ending'] ?? false,
                            onChanged: (value) =>
                                _updateSetting('period_ending', value),
                          ),
                          NotificationToggleWidget(
                            title: 'Late Period Alert',
                            subtitle: '3 days after expected start date',
                            value: _notificationSettings['late_period_alert'] ??
                                false,
                            onChanged: (value) =>
                                _updateSetting('late_period_alert', value),
                          ),
                        ],
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 100.ms),

                      SizedBox(height: 3.h),

                      // Ovulation & Fertility
                      NotificationCategoryWidget(
                        title: 'Ovulation & Fertility',
                        description: 'Track your fertile window and ovulation',
                        icon: Icons.favorite_outline,
                        color: AppTheme.lightTheme.colorScheme.secondary,
                        children: [
                          NotificationToggleWidget(
                            title: 'Fertile Window Opening',
                            subtitle: 'When your fertile window begins',
                            value:
                                _notificationSettings['ovulation_reminder'] ??
                                    false,
                            onChanged: (value) =>
                                _updateSetting('ovulation_reminder', value),
                          ),
                          NotificationToggleWidget(
                            title: 'Peak Fertility Day',
                            subtitle: 'Your predicted ovulation day',
                            value: _notificationSettings['peak_fertility'] ??
                                false,
                            onChanged: (value) =>
                                _updateSetting('peak_fertility', value),
                          ),
                          NotificationToggleWidget(
                            title: 'Ovulation Confirmed',
                            subtitle: 'Based on your symptoms and data',
                            value:
                                _notificationSettings['ovulation_confirmed'] ??
                                    false,
                            onChanged: (value) =>
                                _updateSetting('ovulation_confirmed', value),
                          ),
                        ],
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 200.ms),

                      SizedBox(height: 3.h),

                      // Insights & Tips
                      NotificationCategoryWidget(
                        title: 'Insights & Tips',
                        description: 'Educational content and cycle insights',
                        icon: Icons.insights_outlined,
                        color: AppTheme.lightTheme.colorScheme.tertiary,
                        children: [
                          NotificationToggleWidget(
                            title: 'Weekly Cycle Insights',
                            subtitle: 'Personalized analysis every Sunday',
                            value: _notificationSettings['cycle_insights'] ??
                                false,
                            onChanged: (value) =>
                                _updateSetting('cycle_insights', value),
                          ),
                          NotificationToggleWidget(
                            title: 'Educational Content',
                            subtitle:
                                'Tips and articles about reproductive health',
                            value:
                                _notificationSettings['educational_content'] ??
                                    false,
                            onChanged: (value) =>
                                _updateSetting('educational_content', value),
                          ),
                          NotificationToggleWidget(
                            title: 'Health Recommendations',
                            subtitle: 'Personalized health and wellness tips',
                            value: _notificationSettings[
                                    'health_recommendations'] ??
                                false,
                            onChanged: (value) =>
                                _updateSetting('health_recommendations', value),
                          ),
                        ],
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 300.ms),

                      SizedBox(height: 3.h),

                      // Quiet Hours
                      QuietHoursWidget(
                        startTime: const TimeOfDay(hour: 22, minute: 0),
                        endTime: const TimeOfDay(hour: 8, minute: 0),
                        onTimesChanged: (start, end) {
                          // Handle quiet hours change
                        },
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 400.ms),

                      SizedBox(height: 4.h),

                      // Test Notification Button
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: _sendTestNotification,
                          icon: const Icon(Icons.notification_add),
                          label: const Text('Test Notification'),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.w, vertical: 2.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      )
                          .animate(controller: _fadeController)
                          .fadeIn(delay: 800.ms, duration: 600.ms)
                          .scale(
                              begin: const Offset(0.8, 0.8),
                              delay: 800.ms,
                              duration: 600.ms),

                      SizedBox(height: 2.h),
                    ],
                  ),
                ),
    );
  }

  Widget _buildPermissionRequest() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(6.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off,
              size: 20.w,
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: 4.h),
            Text(
              'Enable Notifications',
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
            Text(
              'Get personalized reminders for your period, ovulation, and health insights. Your privacy is protected - all notifications are processed locally.',
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            ElevatedButton.icon(
              onPressed: _requestPermissions,
              icon: const Icon(Icons.notifications_active),
              label: const Text('Enable Notifications'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateSetting(String key, bool value) async {
    setState(() {
      _notificationSettings[key] = value;
    });

    // Update user profile
    if (_userProfile != null) {
      final updatedProfile = _userProfile!.copyWith(
        notificationPreferences: _notificationSettings,
        updatedAt: DateTime.now(),
      );
      await UserDataService.instance.updateUserProfile(updatedProfile);

      // Update notification service
      await NotificationService.instance
          .updateNotificationPreferences(_notificationSettings);
    }

    // Show feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? 'Notification enabled' : 'Notification disabled'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _requestPermissions() async {
    final hasPermission =
        await NotificationService.instance.requestPermissions();
    if (hasPermission) {
      setState(() {
        _hasPermission = true;
      });
    } else {
      _showPermissionDialog();
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'Notifications are disabled. Please enable them in your device settings to receive period and ovulation reminders.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Open app settings
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }

  void _showNotificationInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline,
                color: AppTheme.lightTheme.colorScheme.primary),
            SizedBox(width: 2.w),
            const Text('About Notifications'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'Smart, personalized notifications that adapt to your cycle:'),
            SizedBox(height: 2.h),
            _buildInfoItem('🔒 Privacy-first: All data stays on your device'),
            _buildInfoItem('⏰ Perfect timing: Based on your unique patterns'),
            _buildInfoItem(
                '🎯 Relevant content: Only what you need, when you need it'),
            _buildInfoItem('🔕 Respectful: Honors quiet hours and preferences'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Text(
        text,
        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(height: 1.4),
      ),
    );
  }

  void _sendTestNotification() {
    NotificationService.instance.showInstantNotification(
      title: '🌸 Test Notification',
      body: 'This is how your HerFlow notifications will look!',
      category: NotificationCategory.general,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Test notification sent!'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

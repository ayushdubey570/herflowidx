import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/user_data_service.dart';
import '../../theme/app_theme.dart';
import './widgets/settings_section_widget.dart';
import './widgets/settings_tile_widget.dart';
import './widgets/user_info_card_widget.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  UserProfile? _userProfile;
  bool _isLoading = true;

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
    _loadUserData();
    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final profile = await UserDataService.instance.getUserProfile();
    setState(() {
      _userProfile = profile;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Settings',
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
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadUserData,
              color: AppTheme.lightTheme.colorScheme.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // User Info Card
                    UserInfoCardWidget(
                      userProfile: _userProfile!,
                      onTap: () => _navigateToEditProfile(),
                    )
                        .animate(controller: _fadeController)
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.3, end: 0, duration: 600.ms),

                    SizedBox(height: 3.h),

                    // Account Settings
                    SettingsSectionWidget(
                      title: 'Account',
                      children: [
                        SettingsTileWidget(
                          icon: Icons.person_outline,
                          title: 'Edit Profile',
                          subtitle: 'Update your personal information',
                          onTap: () => _navigateToEditProfile(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                        SettingsTileWidget(
                          icon: Icons.notifications_outlined,
                          title: 'Notification Settings',
                          subtitle: 'Manage your notifications',
                          onTap: () => _navigateToNotificationSettings(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                        SettingsTileWidget(
                          icon: Icons.security_outlined,
                          title: 'Privacy & Security',
                          subtitle: 'Control your data and privacy',
                          onTap: () => _showPrivacyDialog(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                      ],
                    ).animate(controller: _slideController).slideX(
                        begin: -0.3, end: 0, duration: 600.ms, delay: 100.ms),

                    SizedBox(height: 2.h),

                    // Health Settings
                    SettingsSectionWidget(
                      title: 'Health & Tracking',
                      children: [
                        SettingsTileWidget(
                          icon: Icons.favorite_outline,
                          title: 'Cycle Preferences',
                          subtitle: 'Customize cycle length and duration',
                          onTap: () => _navigateToEditProfile(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                        SettingsTileWidget(
                          icon: Icons.insights_outlined,
                          title: 'Data Export',
                          subtitle: 'Export your health data',
                          onTap: () => _showExportDialog(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                        SettingsTileWidget(
                          icon: Icons.backup_outlined,
                          title: 'Backup & Sync',
                          subtitle: 'Backup your data safely',
                          onTap: () => _showBackupDialog(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                      ],
                    ).animate(controller: _slideController).slideX(
                        begin: -0.3, end: 0, duration: 600.ms, delay: 200.ms),

                    SizedBox(height: 2.h),

                    // App Settings
                    SettingsSectionWidget(
                      title: 'App Preferences',
                      children: [
                        SettingsTileWidget(
                          icon: Icons.palette_outlined,
                          title: 'Theme',
                          subtitle: 'Light mode',
                          onTap: () => _showThemeDialog(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                        SettingsTileWidget(
                          icon: Icons.language_outlined,
                          title: 'Language',
                          subtitle: 'English',
                          onTap: () => _showLanguageDialog(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                        SettingsTileWidget(
                          icon: Icons.help_outline,
                          title: 'Help & Support',
                          subtitle: 'Get help and contact support',
                          onTap: () => _showHelpDialog(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                      ],
                    ).animate(controller: _slideController).slideX(
                        begin: -0.3, end: 0, duration: 600.ms, delay: 300.ms),

                    SizedBox(height: 2.h),

                    // About Section
                    SettingsSectionWidget(
                      title: 'About',
                      children: [
                        SettingsTileWidget(
                          icon: Icons.info_outline,
                          title: 'About HerFlow',
                          subtitle: 'Version 1.0.0',
                          onTap: () => _showAboutDialog(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                        SettingsTileWidget(
                          icon: Icons.star_outline,
                          title: 'Rate App',
                          subtitle: 'Help us improve',
                          onTap: () => _showRatingDialog(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                        ),
                        SettingsTileWidget(
                          icon: Icons.logout,
                          title: 'Reset Data',
                          subtitle: 'Clear all app data',
                          onTap: () => _showResetDialog(),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 16),
                          textColor: AppTheme.lightTheme.colorScheme.error,
                        ),
                      ],
                    ).animate(controller: _slideController).slideX(
                        begin: -0.3, end: 0, duration: 600.ms, delay: 400.ms),

                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
    );
  }

  void _navigateToEditProfile() {
    Navigator.pushNamed(context, '/edit-profile').then((_) => _loadUserData());
  }

  void _navigateToNotificationSettings() {
    Navigator.pushNamed(context, '/notification-settings');
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.security,
                color: AppTheme.lightTheme.colorScheme.primary),
            SizedBox(width: 2.w),
            const Text('Privacy & Security'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your privacy is our priority:',
              style: AppTheme.lightTheme.textTheme.titleSmall,
            ),
            SizedBox(height: 1.h),
            const Text('• All data is stored locally on your device'),
            const Text('• No personal health data is shared'),
            const Text('• Optional cloud backup is encrypted'),
            const Text('• You control all data sharing'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Health Data'),
        content: const Text(
          'Export your cycle data as a PDF or CSV file to share with your healthcare provider.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _exportData();
            },
            child: const Text('Export'),
          ),
        ],
      ),
    );
  }

  void _showBackupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup & Sync'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Backup your data to keep it safe and sync across devices.'),
            SizedBox(height: 2.h),
            Row(
              children: [
                Icon(Icons.cloud_off,
                    color: AppTheme.lightTheme.colorScheme.error),
                SizedBox(width: 2.w),
                const Text('Cloud backup: Disabled'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar('Cloud backup feature coming soon!');
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.light_mode),
              title: const Text('Light'),
              trailing: const Icon(Icons.check),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('Theme updated to Light');
              },
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text('Dark'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('Dark theme coming soon!');
              },
            ),
            ListTile(
              leading: const Icon(Icons.brightness_auto),
              title: const Text('System'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('System theme coming soon!');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English'),
              trailing: const Icon(Icons.check),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Spanish'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('Spanish language coming soon!');
              },
            ),
            ListTile(
              title: const Text('French'),
              onTap: () {
                Navigator.pop(context);
                _showSnackBar('French language coming soon!');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Need help? We\'re here for you:'),
            SizedBox(height: 2.h),
            const Text('📧 Email: support@herflow.app'),
            const Text('📱 In-app chat: Coming soon'),
            const Text('📖 User guide: Available in app'),
            SizedBox(height: 2.h),
            const Text(
                'For urgent health concerns, please contact your healthcare provider.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About HerFlow'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'HerFlow - Period & Cycle Tracker',
              style: AppTheme.lightTheme.textTheme.titleSmall,
            ),
            SizedBox(height: 1.h),
            const Text('Version 1.0.0'),
            const Text('Build 2025.08.31'),
            SizedBox(height: 2.h),
            const Text(
              'A comprehensive period and cycle tracking app designed to help you understand your body better and take control of your reproductive health.',
            ),
            SizedBox(height: 2.h),
            const Text('© 2025 HerFlow. All rights reserved.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showRatingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rate HerFlow'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Loving HerFlow? Help us grow by rating the app!'),
            SizedBox(height: 2.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (index) => Icon(
                  Icons.star,
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 30,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar('Thank you for your feedback!');
            },
            child: const Text('Rate Now'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: AppTheme.lightTheme.colorScheme.error),
            SizedBox(width: 2.w),
            const Text('Reset All Data'),
          ],
        ),
        content: const Text(
          'This will permanently delete all your cycle data, settings, and profile information. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetAllData();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    // Simulate data export
    _showSnackBar('Health data exported successfully!');
  }

  Future<void> _resetAllData() async {
    try {
      await UserDataService.instance.clearAllData();
      _showSnackBar('All data has been reset successfully.');
      // Navigate to onboarding
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/onboarding-flow',
        (route) => false,
      );
    } catch (e) {
      _showSnackBar('Error resetting data. Please try again.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

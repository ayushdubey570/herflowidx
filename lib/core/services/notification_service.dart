import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/cycle_data.dart';
import '../models/user_profile.dart';
import './user_data_service.dart';
import 'user_data_service.dart';

class NotificationService {
  static NotificationService? _instance;
  static NotificationService get instance =>
      _instance ??= NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  SharedPreferences? _prefs;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _prefs = await SharedPreferences.getInstance();

    // Android initialization
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
    await _scheduleRecurringNotifications();
  }

  Future<bool> requestPermissions() async {
    if (await Permission.notification.isDenied) {
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    return true;
  }

  Future<void> _onNotificationTapped(NotificationResponse response) async {
    final payload = response.payload;
    if (payload != null) {
      final data = jsonDecode(payload);
      // Handle navigation based on notification type
      debugPrint('Notification tapped: ${data['type']}');
    }
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    NotificationCategory category = NotificationCategory.general,
  }) async {
    if (!_isInitialized) await initialize();

    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        _getChannelId(category),
        _getChannelName(category),
        channelDescription: _getChannelDescription(category),
        importance: _getImportance(category),
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        color: _getCategoryColor(category),
        playSound: true,
        enableVibration: true,
      ),
      iOS: DarwinNotificationDetails(
        sound: 'default.wav',
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        categoryIdentifier: _getChannelId(category),
      ),
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      _convertToTimeZone(scheduledDate),
      notificationDetails,
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> _scheduleRecurringNotifications() async {
    final userProfile = await UserDataService.instance.getUserProfile();
    final preferences = userProfile.notificationPreferences;

    if (preferences['period_reminder'] == true) {
      await _schedulePeriodReminders();
    }

    if (preferences['ovulation_reminder'] == true) {
      await _scheduleOvulationReminders();
    }

    if (preferences['cycle_insights'] == true) {
      await _scheduleWeeklyInsights();
    }
  }

  Future<void> _schedulePeriodReminders() async {
    final cycleData = await UserDataService.instance.getCycleData();
    if (cycleData.isEmpty) return;

    final currentCycle = UserDataService.instance.getCurrentCycle();
    if (currentCycle == null) return;

    final nextPeriodDate =
        currentCycle.startDate.add(Duration(days: currentCycle.cycleLength));
    final reminderDate = nextPeriodDate.subtract(const Duration(days: 2));

    if (reminderDate.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: 1001,
        title: '🩸 Period Starting Soon',
        body: 'Your period is expected to start in 2 days. Time to prepare!',
        scheduledDate: reminderDate,
        category: NotificationCategory.period,
        payload: jsonEncode({
          'type': 'period_reminder',
          'date': nextPeriodDate.toIso8601String()
        }),
      );
    }

    // Late period alert
    final latePeriodDate = nextPeriodDate.add(const Duration(days: 3));
    if (latePeriodDate.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: 1002,
        title: '⏰ Period Late',
        body:
            'Your period is 3 days late. Consider logging any changes or symptoms.',
        scheduledDate: latePeriodDate,
        category: NotificationCategory.period,
        payload: jsonEncode(
            {'type': 'late_period', 'date': latePeriodDate.toIso8601String()}),
      );
    }
  }

  Future<void> _scheduleOvulationReminders() async {
    final currentCycle = UserDataService.instance.getCurrentCycle();
    if (currentCycle == null) return;

    final ovulationDay = currentCycle.cycleLength ~/ 2;
    final ovulationDate =
        currentCycle.startDate.add(Duration(days: ovulationDay));
    final fertileWindowStart = ovulationDate.subtract(const Duration(days: 3));

    if (fertileWindowStart.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: 2001,
        title: '💚 Fertile Window Opening',
        body:
            'Your fertile window is starting. Perfect time for conception or extra protection!',
        scheduledDate: fertileWindowStart,
        category: NotificationCategory.fertility,
        payload: jsonEncode({
          'type': 'fertile_window',
          'date': fertileWindowStart.toIso8601String()
        }),
      );
    }

    if (ovulationDate.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: 2002,
        title: '🌟 Peak Fertility Day',
        body: 'Today is your predicted ovulation day - peak fertility!',
        scheduledDate: ovulationDate,
        category: NotificationCategory.fertility,
        payload: jsonEncode(
            {'type': 'ovulation', 'date': ovulationDate.toIso8601String()}),
      );
    }
  }

  Future<void> _scheduleWeeklyInsights() async {
    final now = DateTime.now();
    final nextSunday = now.add(Duration(days: 7 - now.weekday));
    final insightTime =
        DateTime(nextSunday.year, nextSunday.month, nextSunday.day, 19, 0);

    if (insightTime.isAfter(DateTime.now())) {
      await scheduleNotification(
        id: 3001,
        title: '📊 Weekly Cycle Insights',
        body: 'Your weekly cycle summary is ready! Discover patterns and tips.',
        scheduledDate: insightTime,
        category: NotificationCategory.insights,
        payload: jsonEncode(
            {'type': 'weekly_insights', 'date': insightTime.toIso8601String()}),
      );
    }
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    NotificationCategory category = NotificationCategory.general,
    String? payload,
  }) async {
    if (!_isInitialized) await initialize();

    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        _getChannelId(category),
        _getChannelName(category),
        channelDescription: _getChannelDescription(category),
        importance: _getImportance(category),
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        color: _getCategoryColor(category),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        categoryIdentifier: _getChannelId(category),
      ),
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> updateNotificationPreferences(
      Map<String, bool> preferences) async {
    await cancelAllNotifications();
    await _scheduleRecurringNotifications();
  }

  // Helper methods for channel management
  String _getChannelId(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.period:
        return 'period_channel';
      case NotificationCategory.fertility:
        return 'fertility_channel';
      case NotificationCategory.insights:
        return 'insights_channel';
      case NotificationCategory.general:
        return 'general_channel';
    }
  }

  String _getChannelName(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.period:
        return 'Period Reminders';
      case NotificationCategory.fertility:
        return 'Fertility & Ovulation';
      case NotificationCategory.insights:
        return 'Cycle Insights';
      case NotificationCategory.general:
        return 'General Notifications';
    }
  }

  String _getChannelDescription(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.period:
        return 'Notifications about upcoming periods and late periods';
      case NotificationCategory.fertility:
        return 'Notifications about fertile windows and ovulation';
      case NotificationCategory.insights:
        return 'Weekly insights and cycle analysis';
      case NotificationCategory.general:
        return 'General app notifications';
    }
  }

  Importance _getImportance(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.period:
      case NotificationCategory.fertility:
        return Importance.high;
      case NotificationCategory.insights:
      case NotificationCategory.general:
        return Importance.defaultImportance;
    }
  }

  Color _getCategoryColor(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.period:
        return const Color(0xFFE53E3E);
      case NotificationCategory.fertility:
        return const Color(0xFF38A169);
      case NotificationCategory.insights:
        return const Color(0xFF3182CE);
      case NotificationCategory.general:
        return const Color(0xFF718096);
    }
  }

  // Timezone conversion helper
  tz.TZDateTime _convertToTimeZone(DateTime dateTime) {
    final tz.Location local = tz.getLocation('UTC');
    return tz.TZDateTime.from(dateTime, local);
  }
}

enum NotificationCategory {
  period,
  fertility,
  insights,
  general,
}
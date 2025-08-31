import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/models/cycle_data.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/user_data_service.dart';
import './widgets/bottom_ad_banner_widget.dart';
import './widgets/cycle_progress_widget.dart';
import './widgets/cycle_trend_chart_widget.dart';
import './widgets/greeting_header_widget.dart';
import './widgets/quick_action_card_widget.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({Key? key}) : super(key: key);

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _slideController;
  final ScrollController _scrollController = ScrollController();

  // Dynamic data
  UserProfile? _userProfile;
  List<CycleData> _cycleData = [];
  Map<String, dynamic> _analytics = {};
  CycleData? _currentCycle;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: 0);
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _loadData();
    _initializeNotifications();
    _slideController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _slideController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      await UserDataService.instance.initialize();
      final profile = await UserDataService.instance.getUserProfile();
      final cycleData = await UserDataService.instance.getCycleData();
      final analytics = UserDataService.instance.getCycleAnalytics();
      final currentCycle = UserDataService.instance.getCurrentCycle();

      setState(() {
        _userProfile = profile;
        _cycleData = cycleData;
        _analytics = analytics;
        _currentCycle = currentCycle;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _initializeNotifications() async {
    await NotificationService.instance.initialize();
  }

  int get currentCycleDay => _currentCycle?.getCurrentCycleDay() ?? 1;
  int get averageCycleLength => _analytics['averageCycleLength'] ?? 28;
  String get currentPhase => _currentCycle?.getCurrentPhase() ?? 'unknown';
  double get _cycleProgress => currentCycleDay / averageCycleLength;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        body: Center(
          child: CircularProgressIndicator(
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTabBar(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _handleRefresh,
                color: AppTheme.lightTheme.colorScheme.primary,
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          SizedBox(height: 2.h),
                          GreetingHeaderWidget(
                            userName: _userProfile?.nickname ?? 'User',
                            cyclePhase: currentPhase,
                          )
                              .animate()
                              .fadeIn(duration: 600.ms)
                              .slideY(begin: 0.3, end: 0, duration: 600.ms),
                          SizedBox(height: 3.h),
                          _buildCycleStatusSection(),
                          SizedBox(height: 4.h),
                          _buildQuickActionsSection(),
                          SizedBox(height: 4.h),
                          _buildTrendsSection(),
                          SizedBox(height: 2.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const BottomAdBannerWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        onTap: _handleTabTap,
        tabs: [
          _buildTab(0, 'home', 'Home'),
          _buildTab(1, 'calendar_today', 'Calendar'),
          _buildTab(2, 'insights', 'Insights'),
          _buildTab(3, 'settings', 'Settings'),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String iconName, String label) {
    final isSelected = _tabController.index == index;

    return Tab(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 5.w,
          ).animate(target: isSelected ? 1 : 0).scale(
              begin: const Offset(1.0, 1.0), end: const Offset(1.1, 1.1)),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCycleStatusSection() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        children: [
          CycleProgressWidget(
            currentDay: currentCycleDay,
            cycleLength: averageCycleLength,
            cyclePhase: currentPhase,
            progressValue: _cycleProgress,
          )
              .animate(controller: _slideController)
              .slideX(begin: -0.3, end: 0, duration: 600.ms, delay: 200.ms),
          SizedBox(height: 2.h),
          Text(
            _getPhaseDescription(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  fontSize: 11.sp,
                ),
            textAlign: TextAlign.center,
          )
              .animate(controller: _slideController)
              .fadeIn(delay: 400.ms, duration: 600.ms),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
          )
              .animate(controller: _slideController)
              .slideX(begin: -0.3, end: 0, duration: 600.ms, delay: 300.ms),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              QuickActionCardWidget(
                title: 'Log Period',
                iconName: 'water_drop',
                backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                onTap: () => _navigateToScreen('/period-logging'),
              )
                  .animate(controller: _slideController)
                  .slideY(begin: 0.3, end: 0, duration: 600.ms, delay: 400.ms),
              QuickActionCardWidget(
                title: 'Track Symptoms',
                iconName: 'favorite',
                backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
                onTap: () => _navigateToScreen('/symptom-tracking'),
              )
                  .animate(controller: _slideController)
                  .slideY(begin: 0.3, end: 0, duration: 600.ms, delay: 500.ms),
              QuickActionCardWidget(
                title: 'Add Notes',
                iconName: 'edit_note',
                backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
                onTap: () => _showNotesDialog(),
              )
                  .animate(controller: _slideController)
                  .slideY(begin: 0.3, end: 0, duration: 600.ms, delay: 600.ms),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsSection() {
    final cycleTrendData = _cycleData
        .take(6)
        .map((cycle) => {
              "cycleLength": cycle.cycleLength,
              "periodDuration": cycle.periodDuration,
              "date": cycle.startDate.toIso8601String(),
              "symptoms": cycle.symptoms.length,
              "mood": cycle.moodRatings['overall'] ?? 5,
            })
        .toList();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cycle Trends',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
          )
              .animate(controller: _slideController)
              .slideX(begin: -0.3, end: 0, duration: 600.ms, delay: 700.ms),
          SizedBox(height: 2.h),
          SizedBox(
            height: 20.h,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                CycleTrendChartWidget(
                  cycleData: cycleTrendData,
                  chartType: 'length',
                ).animate(controller: _slideController).slideX(
                    begin: 0.3, end: 0, duration: 600.ms, delay: 800.ms),
                SizedBox(width: 4.w),
                CycleTrendChartWidget(
                  cycleData: cycleTrendData,
                  chartType: 'duration',
                ).animate(controller: _slideController).slideX(
                    begin: 0.3, end: 0, duration: 600.ms, delay: 900.ms),
                SizedBox(width: 4.w),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getPhaseDescription() {
    switch (currentPhase.toLowerCase()) {
      case 'period':
        return 'Your period is here. Stay hydrated and rest well.';
      case 'fertile':
        return 'You\'re in your fertile window. High chance of conception.';
      case 'ovulation':
        return 'Ovulation day! Peak fertility window.';
      case 'luteal':
        return 'Post-ovulation phase. Watch for PMS symptoms.';
      default:
        return 'Track your cycle for better health insights.';
    }
  }

  void _handleTabTap(int index) {
    switch (index) {
      case 0:
        // Already on home - do nothing
        break;
      case 1:
        _navigateToScreen('/calendar-view');
        break;
      case 2:
        _navigateToScreen('/cycle-insights');
        break;
      case 3:
        _navigateToScreen('/settings');
        break;
    }
  }

  void _navigateToScreen(String route) {
    Navigator.pushNamed(context, route);
  }

  Future<void> _handleRefresh() async {
    await _loadData();
    setState(() {});
  }

  void _showNotesDialog() {
    final TextEditingController notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Daily Notes',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          content: TextField(
            controller: notesController,
            maxLines: 4,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'How are you feeling today?',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Save notes logic here
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notes saved successfully'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}

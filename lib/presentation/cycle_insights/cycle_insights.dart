import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/cycle_chart_widget.dart';
import './widgets/cycle_metrics_card.dart';
import './widgets/educational_card_widget.dart';
import './widgets/insight_detail_card.dart';
import './widgets/progress_indicator_widget.dart';

class CycleInsights extends StatefulWidget {
  const CycleInsights({Key? key}) : super(key: key);

  @override
  State<CycleInsights> createState() => _CycleInsightsState();
}

class _CycleInsightsState extends State<CycleInsights>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  DateTime _lastUpdated = DateTime.now();

  // Mock data for cycle insights
  final List<Map<String, dynamic>> _cycleMetrics = [
    {
      "title": "Avg Cycle",
      "value": "28",
      "subtitle": "days",
      "trend": "Stable",
      "trendColor": Colors.green,
      "trendIcon": Icons.trending_flat,
    },
    {
      "title": "Period",
      "value": "5",
      "subtitle": "days",
      "trend": "Normal",
      "trendColor": Colors.blue,
      "trendIcon": Icons.trending_flat,
    },
    {
      "title": "Accuracy",
      "value": "87%",
      "subtitle": "prediction",
      "trend": "Improving",
      "trendColor": Colors.green,
      "trendIcon": Icons.trending_up,
    },
  ];

  final List<Map<String, dynamic>> _chartData = [
    {"month": "Jan", "cycleLength": 28, "symptoms": 5, "mood": 7},
    {"month": "Feb", "cycleLength": 30, "symptoms": 3, "mood": 8},
    {"month": "Mar", "cycleLength": 27, "symptoms": 6, "mood": 6},
    {"month": "Apr", "cycleLength": 29, "symptoms": 4, "mood": 7},
    {"month": "May", "cycleLength": 28, "symptoms": 5, "mood": 8},
    {"month": "Jun", "cycleLength": 31, "symptoms": 7, "mood": 6},
  ];

  final List<Map<String, dynamic>> _educationalContent = [
    {
      "title": "Understanding Your Menstrual Cycle",
      "description":
          "Learn about the four phases of your cycle and what happens during each stage. Understanding these changes can help you better track your health.",
      "imageUrl":
          "https://images.pexels.com/photos/3985163/pexels-photo-3985163.jpeg?auto=compress&cs=tinysrgb&w=800",
      "category": "Education",
      "readTime": 5,
    },
    {
      "title": "Fertility Awareness and Tracking",
      "description":
          "Discover how to identify your fertile window and understand ovulation signs. This knowledge is valuable for both conception and contraception.",
      "imageUrl":
          "https://images.unsplash.com/photo-1559757148-5c350d0d3c56?auto=format&fit=crop&w=800&q=80",
      "category": "Fertility",
      "readTime": 7,
    },
    {
      "title": "Managing Period Symptoms Naturally",
      "description":
          "Explore natural remedies and lifestyle changes that can help reduce period pain, bloating, and other common symptoms.",
      "imageUrl":
          "https://images.pixabay.com/photo/2017/08/07/14/02/people-2604149_960_720.jpg",
      "category": "Wellness",
      "readTime": 6,
    },
  ];

  final List<Map<String, dynamic>> _insightDetails = [
    {
      "title": "Cycle Pattern Analysis",
      "insight":
          "Your cycle has been consistently around 28-30 days over the past 6 months, which indicates a healthy and regular pattern. This consistency helps improve prediction accuracy.",
      "recommendations": [
        "Continue tracking your cycle daily for best results",
        "Note any lifestyle changes that might affect your cycle",
        "Consider tracking additional symptoms for deeper insights"
      ],
      "icon": Icons.insights,
      "iconColor": Colors.blue,
    },
    {
      "title": "Symptom Correlation",
      "insight":
          "You tend to experience more symptoms during the first 2 days of your period, with cramps and fatigue being the most common. This pattern is typical and manageable.",
      "recommendations": [
        "Plan lighter activities during high-symptom days",
        "Stay hydrated and maintain a balanced diet",
        "Consider gentle exercise like yoga or walking"
      ],
      "icon": Icons.favorite,
      "iconColor": Colors.red,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate data refresh
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isLoading = false;
      _lastUpdated = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Cycle Insights',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              _showExportDialog();
            },
            icon: CustomIconWidget(
              iconName: 'share',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/home-dashboard');
            },
            icon: CustomIconWidget(
              iconName: 'home',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: AppTheme.lightTheme.colorScheme.primary,
        child: CustomScrollView(
          slivers: [
            // Sticky header with metrics
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyHeaderDelegate(
                child: Container(
                  color: AppTheme.lightTheme.scaffoldBackgroundColor,
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  child: Column(
                    children: [
                      // Metrics cards
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Row(
                          children: _cycleMetrics.map((metric) {
                            return Padding(
                              padding: EdgeInsets.only(right: 3.w),
                              child: CycleMetricsCard(
                                title: metric["title"],
                                value: metric["value"],
                                subtitle: metric["subtitle"],
                                trend: metric["trend"],
                                trendColor: metric["trendColor"],
                                trendIcon: metric["trendIcon"],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      // Last updated info
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'update',
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                              size: 16,
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              'Last updated: ${_formatLastUpdated()}',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Progress indicator for insufficient data
            SliverToBoxAdapter(
              child: ProgressIndicatorWidget(
                currentCycles: 4,
                requiredCycles: 6,
                message: 'More data helps us provide better insights',
              ),
            ),

            // Chart section with tabs
            SliverToBoxAdapter(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: AppTheme.lightTheme.colorScheme.primary,
                      unselectedLabelColor:
                          AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      indicatorColor: AppTheme.lightTheme.colorScheme.primary,
                      tabs: const [
                        Tab(text: 'Cycle Length'),
                        Tab(text: 'Symptoms'),
                        Tab(text: 'Mood'),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    SizedBox(
                      height: 35.h,
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          CycleChartWidget(
                            chartData: _chartData,
                            chartType: 'line',
                          ),
                          CycleChartWidget(
                            chartData: _chartData,
                            chartType: 'symptoms',
                          ),
                          CycleChartWidget(
                            chartData: _chartData,
                            chartType: 'mood',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Insight details
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    child: Text(
                      'Personalized Insights',
                      style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ..._insightDetails
                      .map((insight) => GestureDetector(
                            onTap: () => _showInsightDetail(insight),
                            child: InsightDetailCard(
                              title: insight["title"],
                              insight: insight["insight"],
                              recommendations:
                                  (insight["recommendations"] as List)
                                      .cast<String>(),
                              icon: insight["icon"],
                              iconColor: insight["iconColor"],
                            ),
                          ))
                      .toList(),
                ],
              ),
            ),

            // Educational content
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    child: Text(
                      'Educational Content',
                      style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ..._educationalContent
                      .map((content) => EducationalCardWidget(
                            title: content["title"],
                            description: content["description"],
                            imageUrl: content["imageUrl"],
                            category: content["category"],
                            readTime: content["readTime"],
                            onTap: () => _openEducationalContent(content),
                          ))
                      .toList(),
                ],
              ),
            ),

            // Bottom banner ad space
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                height: 8.h,
                margin: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'ads_click',
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Ad Space - Privacy-First Ads',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom padding
            SliverToBoxAdapter(
              child: SizedBox(height: 2.h),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 5, // Cycle Insights tab
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushNamed(context, '/onboarding-flow');
              break;
            case 1:
              Navigator.pushNamed(context, '/home-dashboard');
              break;
            case 2:
              Navigator.pushNamed(context, '/calendar-view');
              break;
            case 3:
              Navigator.pushNamed(context, '/period-logging');
              break;
            case 4:
              Navigator.pushNamed(context, '/symptom-tracking');
              break;
            case 5:
              // Current screen
              break;
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'school',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'school',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.selectedItemColor!,
              size: 24,
            ),
            label: 'Onboarding',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'home',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'home',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.selectedItemColor!,
              size: 24,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'calendar_month',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'calendar_month',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.selectedItemColor!,
              size: 24,
            ),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'water_drop',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'water_drop',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.selectedItemColor!,
              size: 24,
            ),
            label: 'Period',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'favorite',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'favorite',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.selectedItemColor!,
              size: 24,
            ),
            label: 'Symptoms',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'insights',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.selectedItemColor!,
              size: 24,
            ),
            activeIcon: CustomIconWidget(
              iconName: 'insights',
              color: AppTheme
                  .lightTheme.bottomNavigationBarTheme.selectedItemColor!,
              size: 24,
            ),
            label: 'Insights',
          ),
        ],
      ),
    );
  }

  String _formatLastUpdated() {
    final now = DateTime.now();
    final difference = now.difference(_lastUpdated);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  void _showInsightDetail(Map<String, dynamic> insight) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 70.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              margin: EdgeInsets.symmetric(vertical: 2.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(4.w),
                child: InsightDetailCard(
                  title: insight["title"],
                  insight: insight["insight"],
                  recommendations:
                      (insight["recommendations"] as List).cast<String>(),
                  icon: insight["icon"],
                  iconColor: insight["iconColor"],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openEducationalContent(Map<String, dynamic> content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(content["title"]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(content["description"]),
            SizedBox(height: 2.h),
            Text(
              'This content would open in a detailed view with full article content.',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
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
        title: const Text('Export Data'),
        content: const Text(
            'Export your cycle data to share with your healthcare provider?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Simulate export functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data exported successfully!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Export'),
          ),
        ],
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyHeaderDelegate({required this.child});

  @override
  double get minExtent => 20.h;

  @override
  double get maxExtent => 20.h;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}

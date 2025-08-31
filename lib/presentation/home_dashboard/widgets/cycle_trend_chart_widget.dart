import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class CycleTrendChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> cycleData;
  final String chartType;

  const CycleTrendChartWidget({
    Key? key,
    required this.cycleData,
    required this.chartType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70.w,
      height: 20.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chartType == 'length' ? 'Cycle Length' : 'Period Duration',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                ),
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _generateSpots(),
                    isCurved: true,
                    color: chartType == 'length'
                        ? AppTheme.lightTheme.colorScheme.tertiary
                        : AppTheme.lightTheme.colorScheme.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: barData.color!,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: (chartType == 'length'
                              ? AppTheme.lightTheme.colorScheme.tertiary
                              : AppTheme.lightTheme.colorScheme.primary)
                          .withValues(alpha: 0.1),
                    ),
                  ),
                ],
                minX: 0,
                maxX: (cycleData.length - 1).toDouble(),
                minY: chartType == 'length' ? 20 : 3,
                maxY: chartType == 'length' ? 35 : 8,
              ),
            ),
          ),
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Avg: ${_calculateAverage().toStringAsFixed(1)} ${chartType == 'length' ? 'days' : 'days'}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontSize: 9.sp,
                    ),
              ),
              Text(
                'Last 6 cycles',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontSize: 9.sp,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<FlSpot> _generateSpots() {
    return cycleData.asMap().entries.map((entry) {
      int index = entry.key;
      Map<String, dynamic> data = entry.value;
      double value = chartType == 'length'
          ? (data['cycleLength'] as num).toDouble()
          : (data['periodDuration'] as num).toDouble();
      return FlSpot(index.toDouble(), value);
    }).toList();
  }

  double _calculateAverage() {
    if (cycleData.isEmpty) return 0.0;
    double sum = cycleData.fold(0.0, (sum, data) {
      return sum +
          (chartType == 'length'
              ? (data['cycleLength'] as num).toDouble()
              : (data['periodDuration'] as num).toDouble());
    });
    return sum / cycleData.length;
  }
}

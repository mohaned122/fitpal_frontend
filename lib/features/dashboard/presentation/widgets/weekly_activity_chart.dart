import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../progress/domain/models/progress_record.dart';

class WeeklyActivityChart extends StatelessWidget {
  final List<WeeklyActivitySummary> weeklyData;

  const WeeklyActivityChart({super.key, required this.weeklyData});

  @override
  Widget build(BuildContext context) {
    if (weeklyData.isEmpty) {
      return const Text(
        'No workout activity recorded yet.',
        style: TextStyle(color: AppColors.textSecondaryDark),
      );
    }
    final maxMinutes = weeklyData
        .map((item) => item.workoutMinutes)
        .fold<int>(0, (max, minutes) => minutes > max ? minutes : max);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Weekly Activity', style: AppTextStyles.titleMedium()),
              const Row(
                children: [
                  Icon(
                    Icons.flash_on_rounded,
                    color: AppColors.secondary,
                    size: 16,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Active Week',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxMinutes + 10).toDouble(),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.darkSurfaceVariant,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final item = weeklyData[groupIndex];
                      return BarTooltipItem(
                        '${item.workoutMinutes} mins\n${item.workoutsCompleted} workouts',
                        const TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < weeklyData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              weeklyData[index].day,
                              style: const TextStyle(
                                color: AppColors.textSecondaryDark,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: weeklyData.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isCurrentDay = index == DateTime.now().weekday - 1;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: item.workoutMinutes.toDouble(),
                        color: isCurrentDay
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.35),
                        width: 14,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

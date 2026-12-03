import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/models/progress_record.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  Future<void> _showAddWeightDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text(
          'Log weight',
          style: TextStyle(color: AppColors.textPrimaryDark),
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppColors.textPrimaryDark),
            decoration: const InputDecoration(
              hintText: 'Weight in kg',
              suffixText: 'kg',
            ),
            validator: (value) {
              final weight = double.tryParse(value?.trim() ?? '');
              if (weight == null || weight <= 0 || weight > 500) {
                return 'Enter a valid weight';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              try {
                await ref
                    .read(progressRepositoryProvider)
                    .addWeightRecord(double.parse(controller.text.trim()));
                ref.invalidate(weightHistoryProvider);
                ref.invalidate(workoutProgressProvider);
                if (ctx.mounted) Navigator.pop(ctx, true);
              } catch (_) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Weight could not be saved.')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Weight record saved.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(weightHistoryProvider);
    final progressAsync = ref.watch(workoutProgressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              color: AppColors.primary,
            ),
            tooltip: 'Log weight',
            onPressed: () => _showAddWeightDialog(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(weightHistoryProvider);
            ref.invalidate(workoutProgressProvider);
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [
              progressAsync.when(
                data: (progress) => Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Workouts',
                        '${progress.workoutsCompleted}',
                        Icons.fitness_center_rounded,
                        AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _summaryCard(
                        'Training time',
                        '${progress.totalDurationMinutes} min',
                        Icons.timer_outlined,
                        AppColors.secondary,
                      ),
                    ),
                  ],
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) =>
                    const Text('Workout progress could not be loaded.'),
              ),
              const SizedBox(height: 24),
              Text('Weight history', style: AppTextStyles.titleMedium()),
              const SizedBox(height: 12),
              historyAsync.when(
                data: (history) => _weightHistory(history),
                loading: () => const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stack) =>
                    const Text('Weight history could not be loaded.'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _weightHistory(List<WeightRecord> history) {
    final sorted = [...history]..sort((a, b) => a.date.compareTo(b.date));
    if (sorted.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: _cardDecoration(),
        child: const Text(
          'No weight records yet. Use + to log your first measurement.',
          style: TextStyle(color: AppColors.textSecondaryDark),
        ),
      );
    }

    final difference = sorted.last.weightKg - sorted.first.weightKg;
    final minWeight = sorted
        .map((record) => record.weightKg)
        .reduce((a, b) => a < b ? a : b);
    final maxWeight = sorted
        .map((record) => record.weightKg)
        .reduce((a, b) => a > b ? a : b);
    final double padding = ((maxWeight - minWeight) * 0.2)
        .clamp(1.0, 5.0)
        .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recorded measurements',
                    style: TextStyle(color: AppColors.textSecondaryDark),
                  ),
                  Text(
                    '${difference > 0 ? '+' : ''}${difference.toStringAsFixed(1)} kg',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Current: ${sorted.last.weightKg.toStringAsFixed(1)} kg',
                style: AppTextStyles.titleMedium(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 180,
                child: LineChart(
                  LineChartData(
                    minY: minWeight - padding,
                    maxY: maxWeight + padding,
                    gridData: const FlGridData(show: false),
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
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= sorted.length) {
                              return const SizedBox.shrink();
                            }
                            final date = sorted[index].date;
                            return Text(
                              '${date.day}/${date.month}',
                              style: const TextStyle(
                                color: AppColors.textMutedDark,
                                fontSize: 10,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: sorted.asMap().entries.map((entry) {
                          return FlSpot(
                            entry.key.toDouble(),
                            entry.value.weightKg,
                          );
                        }).toList(),
                        isCurved: true,
                        color: AppColors.primary,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.primary.withValues(alpha: 0.15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Weight log', style: AppTextStyles.titleMedium()),
        const SizedBox(height: 10),
        ...sorted.reversed.map(
          (record) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: _cardDecoration(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${record.date.year}-${record.date.month.toString().padLeft(2, '0')}-${record.date.day.toString().padLeft(2, '0')}',
                  style: const TextStyle(color: AppColors.textPrimaryDark),
                ),
                Text(
                  '${record.weightKg.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimaryDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondaryDark,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: AppColors.darkSurface,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.darkBorder),
  );
}

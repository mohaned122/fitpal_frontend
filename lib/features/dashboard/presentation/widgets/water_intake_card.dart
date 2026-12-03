import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../profile/data/repositories/profile_repository.dart';

class WaterIntakeCard extends ConsumerStatefulWidget {
  final double currentWaterLiters;
  final double? targetWaterLiters;
  final ValueChanged<double>? onWaterAdded;

  const WaterIntakeCard({
    super.key,
    required this.currentWaterLiters,
    this.targetWaterLiters,
    this.onWaterAdded,
  });

  @override
  ConsumerState<WaterIntakeCard> createState() => _WaterIntakeCardState();
}

class _WaterIntakeCardState extends ConsumerState<WaterIntakeCard> {
  late double _water;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    _water = widget.currentWaterLiters;
  }

  @override
  void didUpdateWidget(covariant WaterIntakeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentWaterLiters != widget.currentWaterLiters) {
      _water = widget.currentWaterLiters;
    }
  }

  Future<void> _addCup() async {
    setState(() => _isAdding = true);
    try {
      final updated = await ref
          .read(profileRepositoryProvider)
          .recordWaterIntake(0.25);
      if (!mounted) return;
      setState(() {
        _water = updated.liters;
        _isAdding = false;
      });
      ref.invalidate(waterIntakeProvider);
      widget.onWaterAdded?.call(_water);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isAdding = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Water intake could not be saved.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.targetWaterLiters;
    final ratio = target != null && target > 0
        ? (_water / target).clamp(0.0, 1.0)
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.water.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.water_drop_rounded,
              color: AppColors.water,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Water today', style: AppTextStyles.titleMedium()),
                    Text(
                      target != null && target > 0
                          ? '${_water.toStringAsFixed(1)} / ${target.toStringAsFixed(1)} L'
                          : '${_water.toStringAsFixed(2)} L',
                      style: const TextStyle(
                        color: AppColors.water,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                if (ratio != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      backgroundColor: AppColors.darkSurfaceVariant,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.water,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: _isAdding ? null : _addCup,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.water.withValues(alpha: 0.2),
              foregroundColor: AppColors.water,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: _isAdding
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add, size: 20),
            tooltip: 'Add 250ml',
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class WaterIntakeCard extends StatefulWidget {
  final double currentWaterLiters;
  final double targetWaterLiters;
  final ValueChanged<double>? onWaterAdded;

  const WaterIntakeCard({
    super.key,
    required this.currentWaterLiters,
    required this.targetWaterLiters,
    this.onWaterAdded,
  });

  @override
  State<WaterIntakeCard> createState() => _WaterIntakeCardState();
}

class _WaterIntakeCardState extends State<WaterIntakeCard> {
  late double _water;

  @override
  void initState() {
    super.initState();
    _water = widget.currentWaterLiters;
  }

  void _addCup() {
    setState(() {
      _water = (_water + 0.25).clamp(0.0, widget.targetWaterLiters + 1.0);
    });
    if (widget.onWaterAdded != null) {
      widget.onWaterAdded!(_water);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ratio = (_water / widget.targetWaterLiters).clamp(0.0, 1.0);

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
                    Text('Water Hydration', style: AppTextStyles.titleMedium()),
                    Text(
                      '${_water.toStringAsFixed(1)} / ${widget.targetWaterLiters.toStringAsFixed(1)} L',
                      style: const TextStyle(
                        color: AppColors.water,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    backgroundColor: AppColors.darkSurfaceVariant,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.water),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: _addCup,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.water.withValues(alpha: 0.2),
              foregroundColor: AppColors.water,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add, size: 20),
            tooltip: 'Add 250ml',
          ),
        ],
      ),
    );
  }
}

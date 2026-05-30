import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/clara_card.dart';
import 'prediction_model.dart';

class ShapChart extends StatelessWidget {
  final List<FeatureImpact> features;
  const ShapChart({super.key, required this.features});

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) {
      return const ClaraCard(
        padding: EdgeInsets.all(24),
        child: Center(
            child: Text('No SHAP data',
                style: TextStyle(color: ClaraColors.textMuted))),
      );
    }

    final maxImpact = features
        .map((f) => f.impact)
        .reduce((a, b) => a > b ? a : b);

    return ClaraCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        children: [
          // Horizontal bar chart
          ...features.asMap().entries.map((entry) {
            final f = entry.value;
            final pct = maxImpact > 0 ? f.impact / maxImpact : 0.0;
            final isPositive = f.direction == 'positive';
            final color = isPositive ? ClaraColors.teal : ClaraColors.danger;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          f.feature,
                          style: const TextStyle(
                              color: ClaraColors.textSecondary,
                              fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          Icon(
                            isPositive
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            color: color,
                            size: 11,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            f.impact.toStringAsFixed(3),
                            style: TextStyle(
                                color: color,
                                fontSize: 11,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: pct.clamp(0.0, 1.0),
                      backgroundColor: ClaraColors.bgBorder,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Legend(
                  color: ClaraColors.teal, label: 'Increases risk'),
              const SizedBox(width: 20),
              _Legend(
                  color: ClaraColors.danger, label: 'Decreases risk'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
                color: ClaraColors.textSecondary, fontSize: 10)),
      ],
    );
  }
}

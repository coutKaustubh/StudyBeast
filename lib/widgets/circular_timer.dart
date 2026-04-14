import 'package:flutter/material.dart';

import '../constants.dart';

/// Circular countdown; turns red when [secondsLeft] ≤ [warnThreshold].
class CircularTimer extends StatelessWidget {
  const CircularTimer({
    super.key,
    required this.totalSeconds,
    required this.secondsLeft,
    this.warnThreshold = 10,
    this.size = 56,
    this.stroke = 5,
  });

  final int totalSeconds;
  final int secondsLeft;
  final int warnThreshold;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final safeTotal = totalSeconds <= 0 ? 1 : totalSeconds;
    final progress = (secondsLeft.clamp(0, safeTotal)) / safeTotal;
    final urgent = secondsLeft <= warnThreshold;
    final color = urgent ? AppColors.accent : AppColors.primary;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: stroke,
            backgroundColor: AppColors.surface,
            color: color,
            strokeCap: StrokeCap.round,
          ),
          Center(
            child: Text(
              '$secondsLeft',
              style: TextStyle(color: urgent ? AppColors.accent : AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: size * 0.26),
            ),
          ),
        ],
      ),
    );
  }
}

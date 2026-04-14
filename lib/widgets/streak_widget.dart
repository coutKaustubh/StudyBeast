import 'package:flutter/material.dart';

import '../constants.dart';

/// Fire icon with pulsing purple glow (streak).
class StreakWidget extends StatefulWidget {
  const StreakWidget({super.key, this.size = 40, this.streak = 0});

  final double size;
  final int streak;

  @override
  State<StreakWidget> createState() => _StreakWidgetState();
}

class _StreakWidgetState extends State<StreakWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) {
        final glow = 8 + _pulse.value * 14;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35 + _pulse.value * 0.35),
                    blurRadius: glow,
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.15 + _pulse.value * 0.2),
                    blurRadius: glow * 0.8,
                  ),
                ],
              ),
              child: Icon(Icons.local_fire_department_rounded, color: AppColors.warning, size: widget.size),
            ),
            const SizedBox(height: 6),
            Text(
              '${widget.streak} day streak',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        );
      },
    );
  }
}

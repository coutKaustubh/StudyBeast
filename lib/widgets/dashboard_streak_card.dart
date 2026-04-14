import 'package:flutter/material.dart';

import '../constants.dart';

/// Full-width gradient streak card with pulsing 🔥 and 7-day dots.
class DashboardStreakCard extends StatefulWidget {
  const DashboardStreakCard({
    super.key,
    required this.streakDays,
    required this.last7DaysStudied,
  });

  final int streakDays;
  final List<bool> last7DaysStudied;

  @override
  State<DashboardStreakCard> createState() => _DashboardStreakCardState();
}

class _DashboardStreakCardState extends State<DashboardStreakCard> with SingleTickerProviderStateMixin {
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
    final days = widget.last7DaysStudied.length == 7 ? widget.last7DaysStudied : List<bool>.filled(7, false);

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final glow = 10.0 + _pulse.value * 16.0;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35 + _pulse.value * 0.15),
                blurRadius: glow,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.45 + _pulse.value * 0.25),
                          blurRadius: glow,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Text('🔥', style: TextStyle(fontSize: 44)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.streakDays} ${AppStrings.streakDayStreak}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppStrings.streakSubtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  final filled = days[i];
                  final day = DateTime.now().subtract(Duration(days: 6 - i));
                  return Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled ? Colors.white : Colors.white.withValues(alpha: 0.22),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${day.day}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}

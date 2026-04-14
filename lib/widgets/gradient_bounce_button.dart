import 'package:flutter/material.dart';

import '../constants.dart';

/// Primary CTA with purple gradient, ripple, and slight bounce on press.
class GradientBounceButton extends StatefulWidget {
  const GradientBounceButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  State<GradientBounceButton> createState() => _GradientBounceButtonState();
}

class _GradientBounceButtonState extends State<GradientBounceButton> with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    if (widget.onPressed == null || widget.loading) return;
    await _bounce.forward();
    await _bounce.reverse();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.94).chain(CurveTween(curve: Curves.easeOut)), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 0.94, end: 1.03).chain(CurveTween(curve: Curves.elasticOut)), weight: 65),
    ]).animate(_bounce);

    return AnimatedBuilder(
      animation: _bounce,
      builder: (_, __) {
        return Transform.scale(
          scale: _bounce.isDismissed ? 1.0 : scale.value,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: _run,
              child: Ink(
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF8B84FF)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: widget.loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.textPrimary),
                        )
                      : Text(widget.label, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

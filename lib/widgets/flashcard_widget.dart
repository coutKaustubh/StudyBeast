import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants.dart';

/// 3D flip flashcard using [AnimationController].
class FlashcardWidget extends StatefulWidget {
  const FlashcardWidget({
    super.key,
    required this.front,
    required this.back,
    this.controller,
  });

  final String front;
  final String back;
  final FlashcardFlipController? controller;

  @override
  State<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class FlashcardFlipController {
  _FlashcardWidgetState? _state;

  void flip() => _state?.toggle();
}

class _FlashcardWidgetState extends State<FlashcardWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) {
      widget.controller?._state = null;
    }
    _ac.dispose();
    super.dispose();
  }

  void toggle() {
    if (_ac.isCompleted || _ac.status == AnimationStatus.forward) {
      _ac.reverse();
    } else {
      _ac.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: toggle,
      child: AnimatedBuilder(
        animation: _ac,
        builder: (_, __) {
          final angle = _ac.value * math.pi;
          final isBack = angle > math.pi / 2;
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle);
          return Transform(
            alignment: Alignment.center,
            transform: transform,
            child: isBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _Face(text: widget.back, label: 'Answer', accent: AppColors.accent),
                  )
                : _Face(text: widget.front, label: 'Question', accent: AppColors.primary),
          );
        },
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.text, required this.label, required this.accent});

  final String text;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 220),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(color: accent.withValues(alpha: 0.12), blurRadius: 24, offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 1.1)),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(color: AppColors.textPrimary, fontSize: 17, height: 1.4)),
          const SizedBox(height: 12),
          const Text('Tap to flip', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../constants.dart';

/// Animates from 0 to [target] on first layout / when target changes.
class CountUpText extends StatefulWidget {
  const CountUpText({
    super.key,
    required this.target,
    this.style,
    this.duration = const Duration(milliseconds: 900),
    this.prefix = '',
    this.suffix = '',
  });

  final int target;
  final TextStyle? style;
  final Duration duration;
  final String prefix;
  final String suffix;

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  late Animation<int> _anim;
  int _lastTarget = 0;

  @override
  void initState() {
    super.initState();
    _lastTarget = widget.target;
    _anim = IntTween(begin: 0, end: widget.target).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic))
      ..addListener(() => setState(() {}));
    _c.forward();
  }

  @override
  void didUpdateWidget(covariant CountUpText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _c.duration = widget.duration;
      _anim = IntTween(begin: _lastTarget, end: widget.target).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic))
        ..addListener(() => setState(() {}));
      _c.forward(from: 0);
      _lastTarget = widget.target;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _anim.value;
    return Text(
      '${widget.prefix}$v${widget.suffix}',
      style: widget.style ?? const TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w800),
    );
  }
}

/// Animates a percentage from 0 to [target] (one decimal).
class CountUpPercent extends StatefulWidget {
  const CountUpPercent({
    super.key,
    required this.target,
    this.style,
    this.duration = const Duration(milliseconds: 900),
  });

  final double target;
  final TextStyle? style;
  final Duration duration;

  @override
  State<CountUpPercent> createState() => _CountUpPercentState();
}

class _CountUpPercentState extends State<CountUpPercent> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  late Animation<double> _anim;
  double _last = 0;

  @override
  void initState() {
    super.initState();
    _last = widget.target;
    _anim = Tween<double>(begin: 0, end: widget.target).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic))
      ..addListener(() => setState(() {}));
    _c.forward();
  }

  @override
  void didUpdateWidget(covariant CountUpPercent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _c.duration = widget.duration;
      _anim = Tween<double>(begin: _last, end: widget.target).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic))
        ..addListener(() => setState(() {}));
      _c.forward(from: 0);
      _last = widget.target;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = _anim.value;
    return Text(
      '${v.toStringAsFixed(1)}%',
      style: widget.style ?? const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800),
    );
  }
}

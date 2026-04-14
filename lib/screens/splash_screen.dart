import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/auth_provider.dart';
import '../utils/app_page_route.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);
  late final AnimationController _fadeTitle = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final AnimationController _fadeTag = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  Timer? _timer;
  Timer? _tagDelayTimer;

  @override
  void initState() {
    super.initState();
    _fadeTitle.forward();
    _tagDelayTimer = Timer(const Duration(milliseconds: 280), () {
      if (mounted) _fadeTag.forward();
    });
    _timer = Timer(const Duration(milliseconds: 2500), _goNext);
  }

  Future<void> _goNext() async {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    await auth.loadSession();
    if (!mounted) return;
    final next = auth.userId != null ? const HomeScreen() : const LoginScreen();
    Navigator.of(context).pushReplacement(buildFadeRoute(next));
  }

  @override
  void dispose() {
    _tagDelayTimer?.cancel();
    _timer?.cancel();
    _glow.dispose();
    _fadeTitle.dispose();
    _fadeTag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _glow,
              builder: (_, __) {
                final t = _glow.value;
                return Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25 + t * 0.35),
                        blurRadius: 28 + t * 22,
                        spreadRadius: 2 + t * 3,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.bolt_rounded, size: 72, color: AppColors.primary),
                );
              },
            ),
            const SizedBox(height: 28),
            FadeTransition(
              opacity: CurvedAnimation(parent: _fadeTitle, curve: Curves.easeOut),
              child: const Text(
                'StudyBeast',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FadeTransition(
              opacity: CurvedAnimation(parent: _fadeTag, curve: Curves.easeOut),
              child: const Text(
                'Study Smarter, Not Harder',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

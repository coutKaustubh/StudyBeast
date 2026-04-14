import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/quiz_provider.dart';
import '../services/gemini_service.dart';
import '../utils/app_page_route.dart';
import '../widgets/count_up_text.dart';
import 'subject_detail_screen.dart';

class QuizResultScreen extends StatefulWidget {
  const QuizResultScreen({super.key});

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  String _motivation = '';
  bool _loadingLine = true;

  @override
  void initState() {
    super.initState();
    _pop.forward();
    _loadMotivation();
  }

  Future<void> _loadMotivation() async {
    final s = context.read<QuizProvider>().lastSummary;
    if (s == null) {
      setState(() => _loadingLine = false);
      return;
    }
    final g = GeminiService();
    if (!g.isConfigured) {
      setState(() {
        _motivation = 'Great effort — keep practicing!';
        _loadingLine = false;
      });
      return;
    }
    try {
      final line = await g.generateMotivationalMessage(
        score: s.correct,
        total: s.total,
        accuracyPercent: s.accuracyPercent,
      );
      if (mounted) setState(() {
        _motivation = line.isEmpty ? 'Keep going — every quiz makes you sharper.' : line;
        _loadingLine = false;
      });
    } catch (_) {
      if (mounted) setState(() {
        _motivation = 'Keep practicing — consistency beats perfection.';
        _loadingLine = false;
      });
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  String _gradeLetter(double pct) {
    if (pct >= 90) return 'S';
    if (pct >= 80) return 'A';
    if (pct >= 70) return 'B';
    if (pct >= 60) return 'C';
    if (pct >= 50) return 'D';
    return 'D';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<QuizProvider>().lastSummary;
    if (s == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.background, title: const Text('Result')),
        body: const Center(child: Text('No result data.', style: TextStyle(color: AppColors.textSecondary))),
      );
    }
    final wrong = s.total - s.correct - s.skipped;
    final pct = s.accuracyPercent;
    final high = pct >= 70;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Result', style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (high)
            const Icon(Icons.celebration_rounded, size: 56, color: AppColors.warning),
          const SizedBox(height: 12),
          ScaleTransition(
            scale: CurvedAnimation(parent: _pop, curve: Curves.elasticOut),
            child: Center(
              child: Column(
                children: [
                  const Text('Score', style: TextStyle(color: AppColors.textSecondary)),
                  CountUpText(
                    target: s.correct,
                    suffix: '/${s.total}',
                    duration: const Duration(milliseconds: 1100),
                    style: const TextStyle(color: AppColors.success, fontSize: 44, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Text('${pct.toStringAsFixed(0)}% accuracy', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
                  Text('Time: ${s.seconds}s', style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  Chip(
                    label: Text('Grade ${_gradeLetter(pct)}', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
                    backgroundColor: AppColors.primary.withValues(alpha: 0.25),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _statPill('Correct', '${s.correct}', AppColors.success)),
              const SizedBox(width: 8),
              Expanded(child: _statPill('Wrong', '$wrong', AppColors.error)),
              const SizedBox(width: 8),
              Expanded(child: _statPill('Skipped', '${s.skipped}', AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 20),
          if (_loadingLine)
            const LinearProgressIndicator(color: AppColors.primary, backgroundColor: AppColors.surface)
          else
            Text(_motivation, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textPrimary, height: 1.4)),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                backgroundColor: AppColors.card,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                builder: (c) {
                  return DraggableScrollableSheet(
                    expand: false,
                    initialChildSize: 0.65,
                    maxChildSize: 0.92,
                    builder: (_, scroll) {
                      return ListView(
                        controller: scroll,
                        padding: const EdgeInsets.all(16),
                        children: [
                          Text(AppStrings.reviewAnswers, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 18)),
                          const SizedBox(height: 12),
                          ...s.reviews.map((r) {
                            final q = r.question;
                            final ca = q.correctAnswer;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Material(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(q.questionText, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 6),
                                      Text('Your answer: ${r.userAnswer ?? '—'}', style: TextStyle(color: r.wasCorrect ? AppColors.success : AppColors.error)),
                                      Text('Correct: $ca', style: const TextStyle(color: AppColors.success)),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  );
                },
              );
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.surface, foregroundColor: AppColors.textPrimary),
            child: Text(AppStrings.reviewAnswers),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () {
              context.read<QuizProvider>().reset();
              Navigator.of(context).pushReplacement(buildSlideFadeRoute(SubjectDetailScreen(subjectId: s.subjectId)));
            },
            child: Text(AppStrings.tryAgain),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () {
              context.read<QuizProvider>().reset();
              Navigator.of(context).pushReplacement(buildSlideFadeRoute(SubjectDetailScreen(subjectId: s.subjectId)));
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(AppStrings.backToSubject),
          ),
        ],
      ),
    );
  }

  static Widget _statPill(String label, String value, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.surface)),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: c, fontWeight: FontWeight.w900, fontSize: 20)),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/question_model.dart';
import '../providers/quiz_provider.dart';
import '../utils/app_page_route.dart';
import '../widgets/circular_timer.dart';
import 'quiz_result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    this.secondsPerQuestion = 30,
    this.materialIds,
  });

  final int secondsPerQuestion;
  final List<int>? materialIds;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  Timer? _timer;
  int _left = 30;
  String? _picked;
  bool _revealed = false;
  final _fillCtrl = TextEditingController();
  int _sessionStart = 0;

  @override
  void initState() {
    super.initState();
    _sessionStart = DateTime.now().millisecondsSinceEpoch;
    _left = widget.secondsPerQuestion;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _left = widget.secondsPerQuestion;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _revealed) return;
      if (_left <= 0) {
        _timer?.cancel();
        _onTimeout();
        return;
      }
      setState(() => _left--);
    });
  }

  Future<void> _onTimeout() async {
    if (_revealed) return;
    final q = context.read<QuizProvider>().currentQuestion;
    if (q == null) return;
    await _answer(null, skipped: false, timedOut: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fillCtrl.dispose();
    super.dispose();
  }

  Future<void> _answer(String? userAnswer, {required bool skipped, required bool timedOut}) async {
    final qp = context.read<QuizProvider>();
    final q = qp.currentQuestion;
    if (q == null || _revealed) return;
    setState(() {
      _revealed = true;
      _picked = userAnswer;
    });
    _timer?.cancel();
    await qp.submitAnswer(q: q, userAnswer: userAnswer, skipped: skipped, timedOut: timedOut);
    if (mounted) setState(() {});
  }

  Future<void> _next() async {
    final qp = context.read<QuizProvider>();
    qp.advance();
    if (qp.isDone) {
      final elapsed = ((DateTime.now().millisecondsSinceEpoch - _sessionStart) / 1000).round();
      await qp.finalizeSession(elapsed);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(buildSlideFadeRoute(const QuizResultScreen()));
      return;
    }
    setState(() {
      _picked = null;
      _revealed = false;
      _fillCtrl.clear();
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final qp = context.watch<QuizProvider>();
    final q = qp.currentQuestion;
    final name = qp.subjectName;
    final idx = qp.currentIndex;
    final total = qp.total;

    if (q == null || total == 0) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.background, title: const Text('Quiz')),
        body: const Center(child: Text('No questions loaded.', style: TextStyle(color: AppColors.textSecondary))),
      );
    }

    final t = q.questionType.toLowerCase();
    final progress = ((idx + (_revealed ? 1 : 0)) / total).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
            Text('${idx + 1}/$total', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircularTimer(
              totalSeconds: widget.secondsPerQuestion,
              secondsLeft: _left.clamp(0, widget.secondsPerQuestion),
              warnThreshold: 10,
              size: 52,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(value: progress, minHeight: 3, backgroundColor: AppColors.surface, color: AppColors.primary),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.surface),
                  ),
                  child: Text(
                    q.questionText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, height: 1.35, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 20),
                if (t == 'mcq') _mcqOptions(q),
                if (t == 'truefalse') _tf(q),
                if (t == 'fillinblank') _fill(),
                if (_revealed) ...[
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _next,
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size.fromHeight(48)),
                    child: Text(qp.hasNext ? AppStrings.nextQuestion : AppStrings.finishQuiz),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mcqOptions(QuestionModel q) {
    final opts = [('A', q.optionA), ('B', q.optionB), ('C', q.optionC), ('D', q.optionD)];
    return Column(
      children: opts.map((e) {
        final letter = e.$1;
        final text = e.$2;
        if (text.isEmpty) return const SizedBox.shrink();
        final selected = _picked == letter;
        final ca = q.correctAnswer.toUpperCase().trim();
        Color border = AppColors.primary.withValues(alpha: 0.5);
        Color fill = AppColors.surface;
        if (_revealed) {
          if (letter == ca) {
            fill = AppColors.success.withValues(alpha: 0.25);
            border = AppColors.success;
          } else if (selected && letter != ca) {
            fill = AppColors.error.withValues(alpha: 0.2);
            border = AppColors.error;
          }
        } else if (selected) {
          fill = AppColors.primary.withValues(alpha: 0.35);
          border = AppColors.primary;
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: fill,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _revealed
                  ? null
                  : () {
                      _answer(letter, skipped: false, timedOut: false);
                    },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border, width: 1.5),
                ),
                child: Row(
                  children: [
                    Text('$letter.', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(text, style: const TextStyle(color: AppColors.textPrimary))),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _tf(QuestionModel q) {
    final ca = q.correctAnswer.toLowerCase().trim();
    Widget chip(String label, String value) {
      final selected = _picked?.toLowerCase() == value;
      Color border = AppColors.surface;
      Color bg = AppColors.card;
      if (_revealed) {
        if (value == ca) {
          bg = AppColors.success.withValues(alpha: 0.25);
          border = AppColors.success;
        } else if (selected && value != ca) {
          bg = AppColors.error.withValues(alpha: 0.2);
          border = AppColors.error;
        }
      } else if (selected) {
        bg = AppColors.primary.withValues(alpha: 0.35);
        border = AppColors.primary;
      }
      return Expanded(
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _revealed
                ? null
                : () {
                    _answer(value, skipped: false, timedOut: false);
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 22),
              alignment: Alignment.center,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
              child: Text(label, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 18)),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        chip('True', 'true'),
        const SizedBox(width: 12),
        chip('False', 'false'),
      ],
    );
  }

  Widget _fill() {
    return Column(
      children: [
        TextField(
          controller: _fillCtrl,
          enabled: !_revealed,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(hintText: 'Your answer'),
        ),
        const SizedBox(height: 12),
        if (!_revealed)
          FilledButton(
            onPressed: () {
              final a = _fillCtrl.text.trim();
              _answer(a.isEmpty ? null : a, skipped: a.isEmpty, timedOut: false);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Submit answer'),
          ),
      ],
    );
  }
}

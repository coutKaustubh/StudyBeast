import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/subject_model.dart';
import '../providers/auth_provider.dart';
import '../providers/subject_provider.dart';
import '../services/gemini_service.dart';

class DoubtSolverScreen extends StatefulWidget {
  const DoubtSolverScreen({super.key});

  @override
  State<DoubtSolverScreen> createState() => _DoubtSolverScreenState();
}

class _DoubtSolverScreenState extends State<DoubtSolverScreen> with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _gemini = GeminiService();
  final List<_Msg> _msgs = [];
  int? _subjectId;
  bool _typing = false;
  late final AnimationController _dots = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().userId ?? 0;
      context.read<SubjectProvider>().loadForUser(uid);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    _dots.dispose();
    super.dispose();
  }

  Future<void> _send({String? override}) async {
    final text = (override ?? _ctrl.text).trim();
    if (text.isEmpty) return;
    if (!_gemini.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.geminiKeyHintBody)));
      return;
    }
    setState(() {
      _msgs.add(_Msg(role: 'user', text: text));
      _ctrl.clear();
      _typing = true;
    });
    _scrollBottom();

    String? subName;
    if (_subjectId != null) {
      final list = context.read<SubjectProvider>().subjects;
      try {
        subName = list.firstWhere((s) => s.id == _subjectId).name;
      } catch (_) {}
    }

    final history = _msgs.map((m) => {'role': m.role, 'text': m.text}).toList();
    try {
      final reply = await _gemini.solveDoubt(messages: history, subjectContext: subName);
      setState(() {
        _typing = false;
        _msgs.add(_Msg(role: 'assistant', text: reply.isEmpty ? '…' : reply));
      });
    } catch (_) {
      setState(() => _typing = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.aiUnavailable)));
    }
    _scrollBottom();
  }

  void _scrollBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final subjects = context.watch<SubjectProvider>().subjects;
    final uid = context.watch<AuthProvider>().userId ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Doubt solver', style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                hint: const Text('Subject', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                value: _subjectId != null && subjects.any((s) => s.id == _subjectId) ? _subjectId : null,
                dropdownColor: AppColors.card,
                items: subjects
                    .map((SubjectModel s) => DropdownMenuItem(value: s.id, child: Text(s.name, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13))))
                    .toList(),
                onChanged: (v) => setState(() => _subjectId = v),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              itemCount: _msgs.length + (_typing ? 1 : 0),
              itemBuilder: (context, i) {
                if (_typing && i == _msgs.length) {
                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        _dot(0),
                        const SizedBox(width: 4),
                        _dot(1),
                        const SizedBox(width: 4),
                        _dot(2),
                      ],
                    ),
                  );
                }
                final m = _msgs[i];
                final user = m.role == 'user';
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 220),
                  builder: (_, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, (1 - t) * 12), child: child)),
                  child: Align(
                    alignment: user ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
                      decoration: BoxDecoration(
                        color: user ? AppColors.primary : AppColors.card,
                        borderRadius: BorderRadius.circular(14).copyWith(bottomRight: user ? const Radius.circular(4) : null, bottomLeft: user ? null : const Radius.circular(4)),
                        border: user ? null : Border.all(color: AppColors.surface),
                      ),
                      child: Text(m.text, style: TextStyle(color: user ? AppColors.textPrimary : AppColors.textPrimary, height: 1.35)),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_msgs.isNotEmpty && _msgs.last.role == 'assistant')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => _send(override: 'Explain the last answer differently.'),
                    child: Text(AppStrings.explainDifferently, style: const TextStyle(color: AppColors.primary)),
                  ),
                  TextButton(
                    onPressed: () => _send(override: 'Give a simple real-life example for India.'),
                    child: Text(AppStrings.giveExample, style: const TextStyle(color: AppColors.primary)),
                  ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: AppStrings.doubtHint,
                        hintStyle: const TextStyle(color: AppColors.textSecondary),
                        filled: true,
                        fillColor: AppColors.card,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: uid <= 0 ? null : () => _send(),
                    icon: const Icon(Icons.send_rounded),
                    style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(int i) {
    return AnimatedBuilder(
      animation: _dots,
      builder: (_, __) {
        final v = ((_dots.value + i * 0.2) % 1.0);
        final o = 0.35 + v * 0.65;
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: AppColors.textSecondary.withValues(alpha: o), shape: BoxShape.circle),
        );
      },
    );
  }
}

class _Msg {
  _Msg({required this.role, required this.text});

  final String role;
  final String text;
}

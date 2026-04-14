import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../database/db_helper.dart';
import '../models/subject_model.dart';
import '../providers/auth_provider.dart';
import '../providers/home_nav_provider.dart';
import '../providers/quiz_provider.dart';
import '../providers/scan_context_provider.dart';
import '../utils/app_page_route.dart';
import '../widgets/animated_card.dart';
import '../widgets/shimmer_card.dart';
import 'analytics_screen.dart';
import 'flashcard_screen.dart';
import 'quiz_screen.dart';

class SubjectDetailScreen extends StatefulWidget {
  const SubjectDetailScreen({super.key, required this.subjectId});

  final int subjectId;

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  SubjectModel? _subject;
  List<Map<String, Object?>> _materials = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final row = await DbHelper.instance.getSubjectById(widget.subjectId);
    if (row != null) {
      _subject = SubjectModel.fromMap(row);
      _materials = await DbHelper.instance.getMaterialsForSubject(widget.subjectId, limit: 50);
    } else {
      _subject = null;
      _materials = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<List<int>?> _pickMaterialsForAction() async {
    if (_materials.isEmpty) {
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Scan some notes first to start a quiz')));
      return null;
    }
    if (_materials.length == 1) {
      final onlyId = (_materials.first['id'] as int?) ?? 0;
      if (onlyId > 0) return [onlyId];
      return null;
    }
    return _showMaterialSelectionSheet();
  }

  Future<List<int>?> _showMaterialSelectionSheet() async {
    final items = _materials
        .map((m) => (
              id: (m['id'] as int?) ?? -1,
              title: (m['title'] as String?) ?? 'Untitled scan',
              createdAt: (m['created_at'] as String?) ?? '',
              qCount: ((m['question_count'] as num?) ?? 0).toInt(),
            ))
        .where((m) => m.id > 0)
        .toList();
    if (items.isEmpty) return null;

    return showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        var selected = items.map((e) => e.id).toSet();
        var mode = 'all';
        return StatefulBuilder(
          builder: (ctx, setSt) {
            final selectedCount = selected.length;
            final totalQuestions = items.where((e) => selected.contains(e.id)).fold<int>(0, (a, b) => a + b.qCount);
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select study material', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('Choose which scans to include', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: mode == 'all',
                        onSelected: (_) => setSt(() {
                          mode = 'all';
                          selected = items.map((e) => e.id).toSet();
                        }),
                      ),
                      ChoiceChip(
                        label: const Text('Custom'),
                        selected: mode == 'custom',
                        onSelected: (_) => setSt(() => mode = 'custom'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final checked = selected.contains(item.id);
                        final dt = DateTime.tryParse(item.createdAt);
                        final dateStr = dt != null ? DateFormat.yMMMd().format(dt.toLocal()) : '—';
                        return Material(
                          color: AppColors.surface.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setSt(() {
                              mode = 'custom';
                              if (checked) {
                                selected.remove(item.id);
                              } else {
                                selected.add(item.id);
                              }
                            }),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: checked,
                                    onChanged: (_) => setSt(() {
                                      mode = 'custom';
                                      if (checked) {
                                        selected.remove(item.id);
                                      } else {
                                        selected.add(item.id);
                                      }
                                    }),
                                    activeColor: AppColors.primary,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 2),
                                        Text(dateStr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Text('${item.qCount} Q', style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$selectedCount scans selected · $totalQuestions total questions',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: selected.isEmpty ? null : () => Navigator.pop(ctx, selected.toList()),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      backgroundColor: selected.isEmpty ? AppColors.surface : AppColors.primary,
                    ),
                    child: const Text('Continue'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openQuizSettings(BuildContext context, List<int> materialIds) async {
    final auth = context.read<AuthProvider>();
    final uid = auth.userId ?? 0;
    if (uid <= 0 || _subject == null) return;

    int qCount = 10;
    String diff = 'all';
    final types = <String>{'mcq', 'truefalse', 'fillinblank'};
    int perQ = 30;

    final go = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSt) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(AppStrings.quizSettingsTitle, style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  const Text('Number of questions', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  Wrap(
                    spacing: 8,
                    children: [5, 10, 15, 20].map((n) {
                      return ChoiceChip(
                        label: Text('$n'),
                        selected: qCount == n,
                        onSelected: (_) => setSt(() => qCount = n),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  const Text('Difficulty', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  Wrap(
                    spacing: 8,
                    children: ['all', 'easy', 'medium', 'hard'].map((d) {
                      return ChoiceChip(
                        label: Text(d),
                        selected: diff == d,
                        onSelected: (_) => setSt(() => diff = d),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  const Text('Time per question', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  Wrap(
                    spacing: 8,
                    children: [15, 30, 60].map((s) {
                      return ChoiceChip(
                        label: Text('${s}s'),
                        selected: perQ == s,
                        onSelected: (_) => setSt(() => perQ = s),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                    child: Text(AppStrings.startQuiz),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (go != true || !context.mounted) return;

    await context.read<QuizProvider>().prepareQuiz(
          userId: uid,
          subjectId: _subject!.id,
          subjectName: _subject!.name,
          questionCount: qCount,
          difficultyFilter: diff,
          types: types.toList(),
          materialIds: materialIds,
        );
    if (!context.mounted) return;
    if (context.read<QuizProvider>().total == 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add questions via Scan first.')));
      return;
    }
    if (!context.mounted) return;
    Navigator.of(context).push(buildSlideFadeRoute(QuizScreen(secondsPerQuestion: perQ, materialIds: materialIds)));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.background, title: const Text('…', style: TextStyle(color: AppColors.textPrimary))),
        body: const Padding(padding: EdgeInsets.all(20), child: ShimmerCard(height: 200, borderRadius: 20)),
      );
    }
    if (_subject == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.background),
        body: const Center(child: Text('Subject not found.', style: TextStyle(color: AppColors.textSecondary))),
      );
    }
    final s = _subject!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text('${s.emoji} ${s.name}', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textPrimary),
            onPressed: _reload,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
              children: [
                _ActionTile(emoji: '📸', title: 'Scan Notes', subtitle: 'AI extract', onTap: () {
                  context.read<ScanContextProvider>().setPresetSubject(s.id);
                  context.read<HomeNavProvider>().setIndex(2);
                  Navigator.of(context).pop();
                }),
                _ActionTile(
                  emoji: '🎯',
                  title: 'Start Quiz',
                  subtitle: 'Timed practice',
                  onTap: () async {
                    final selectedIds = await _pickMaterialsForAction();
                    if (selectedIds == null || selectedIds.isEmpty || !context.mounted) return;
                    await _openQuizSettings(context, selectedIds);
                  },
                ),
                _ActionTile(
                  emoji: '🃏',
                  title: 'Flashcards',
                  subtitle: 'Flip review',
                  onTap: () async {
                    final selectedIds = await _pickMaterialsForAction();
                    if (selectedIds == null || selectedIds.isEmpty || !context.mounted) return;
                    Navigator.of(context).push(
                      buildSlideFadeRoute(FlashcardScreen(subjectId: s.id, subjectName: s.name, materialIds: selectedIds)),
                    );
                  },
                ),
                _ActionTile(
                  emoji: '📊',
                  title: 'Analytics',
                  subtitle: 'This subject',
                  onTap: () async {
                    final selectedIds = await _pickMaterialsForAction();
                    if (selectedIds == null || selectedIds.isEmpty || !context.mounted) return;
                    Navigator.of(context).push(
                      buildSlideFadeRoute(AnalyticsScreen(subjectId: s.id, subjectName: s.name, materialIds: selectedIds)),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Recent materials', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            if (_materials.isEmpty)
              const Text('No materials yet. Scan from the center tab.', style: TextStyle(color: AppColors.textSecondary))
            else
              ..._materials.map((m) {
                final title = m['title'] as String? ?? '';
                final created = m['created_at'] as String? ?? '';
                final nq = ((m['question_count'] as num?) ?? 0).toInt();
                final dt = DateTime.tryParse(created);
                final dateStr = dt != null ? DateFormat.yMMMd().format(dt.toLocal()) : '—';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    child: ListTile(
                      title: Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                      subtitle: Text('$dateStr · $nq questions', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.emoji, required this.title, required this.subtitle, required this.onTap});

  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 30)),
          const Spacer(),
          Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
          Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

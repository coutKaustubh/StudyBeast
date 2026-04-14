import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../database/db_helper.dart';
import '../models/subject_model.dart';
import '../providers/auth_provider.dart';
import '../providers/subject_provider.dart';
import '../utils/app_page_route.dart';
import '../widgets/animated_card.dart';
import '../widgets/shimmer_card.dart';
import 'subject_detail_screen.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      await auth.loadSession();
      final uid = auth.userId ?? 0;
      if (uid > 0) {
        context.read<SubjectProvider>().loadForUser(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final sp = context.watch<SubjectProvider>();
    final uid = auth.userId ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final uid = context.read<AuthProvider>().userId ?? 0;
          if (uid > 0) _openAddSheet(context, uid);
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded),
        label: Text(AppStrings.addSubject),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => sp.loadForUser(uid),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppStrings.navSubjects, style: const TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      const Text('Tap a subject to study. Long-press to delete.', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),
              if (sp.loading)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.92),
                    delegate: SliverChildBuilderDelegate((_, i) => const ShimmerCard(height: 140, borderRadius: 16), childCount: 4),
                  ),
                )
              else if (sp.subjects.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.menu_book_outlined, size: 56, color: AppColors.primary.withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          Text(AppStrings.addSubject, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
                          const SizedBox(height: 8),
                          const Text('Create a subject, then scan notes from the center tab.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.92),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final s = sp.subjects[i];
                        return _SubjectGridTile(
                          subject: s,
                          onTap: () => Navigator.of(context).push(buildSlideFadeRoute(SubjectDetailScreen(subjectId: s.id))),
                          onLongPress: () => _confirmDelete(context, s, uid),
                        );
                      },
                      childCount: sp.subjects.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, SubjectModel s, int uid) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Delete subject?', style: TextStyle(color: AppColors.textPrimary)),
        content: Text('Delete "${s.name}" and all its materials?', style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), style: FilledButton.styleFrom(backgroundColor: AppColors.error), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<SubjectProvider>().deleteSubject(id: s.id, userId: uid);
    }
  }

  Future<void> _openAddSheet(BuildContext context, int userId) async {
    final nameCtrl = TextEditingController();
    String emoji = kSubjectEmojiPicker.first;
    String color = kSubjectAccentColors.first;
    DateTime? exam;
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('New subject', style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: nameCtrl,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(labelText: 'Subject name *'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      if (v.trim().length < 2) return 'Min 2 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text('Emoji', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 6),
                  StatefulBuilder(
                    builder: (context, setSt) {
                      return Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: kSubjectEmojiPicker.map((e) {
                          final sel = e == emoji;
                          return InkWell(
                            onTap: () => setSt(() => emoji = e),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: sel ? AppColors.primary : AppColors.surface, width: sel ? 2 : 1),
                              ),
                              child: Text(e, style: const TextStyle(fontSize: 22)),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text('Color', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  StatefulBuilder(
                    builder: (context, setSt) {
                      return Row(
                        children: kSubjectAccentColors.map((c) {
                          final sel = c == color;
                          return GestureDetector(
                            onTap: () => setSt(() => color = c),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8, top: 6),
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.tryParseHex(c),
                                border: Border.all(color: sel ? AppColors.textPrimary : Colors.transparent, width: 2),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                      );
                      if (d != null) exam = d;
                    },
                    child: Text(exam == null ? 'Exam date (optional)' : 'Exam: ${exam!.toLocal().toString().split(' ').first}'),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      await context.read<SubjectProvider>().addSubject(
                            userId: userId,
                            name: nameCtrl.text,
                            emoji: emoji,
                            color: color,
                            examDate: exam?.toIso8601String(),
                          );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SubjectGridTile extends StatelessWidget {
  const _SubjectGridTile({required this.subject, required this.onTap, required this.onLongPress});

  final SubjectModel subject;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
        return FutureBuilder<_SubStats>(
      future: _loadStats(subject.id),
      builder: (context, snap) {
        final st = snap.data ?? _SubStats.empty();
        final accent = AppColors.tryParseHex(subject.color);
        return GestureDetector(
          onLongPress: onLongPress,
          child: AnimatedCard(
            onTap: onTap,
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Container(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: accent, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(subject.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 6),
                  Text(subject.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                  const Spacer(),
                  Text('${st.materials} materials · ${st.questions} Q', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  Text('${st.accuracy.round()}% accuracy', style: TextStyle(color: st.accuracy >= 70 ? AppColors.success : AppColors.warning, fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<_SubStats> _loadStats(int subjectId) async {
    final db = DbHelper.instance;
    final mats = await db.countMaterialsForSubject(subjectId);
    final qs = await db.countQuestionsForSubject(subjectId);
    final acc = await db.accuracyForSubject(subjectId);
    return _SubStats(materials: mats, questions: qs, accuracy: acc);
  }
}

class _SubStats {
  _SubStats({required this.materials, required this.questions, required this.accuracy});

  factory _SubStats.empty() => _SubStats(materials: 0, questions: 0, accuracy: 0);

  final int materials;
  final int questions;
  final double accuracy;
}

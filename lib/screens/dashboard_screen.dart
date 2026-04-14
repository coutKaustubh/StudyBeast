import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/home_nav_provider.dart';
import '../providers/subject_provider.dart';
import '../utils/app_page_route.dart';
import '../widgets/count_up_text.dart';
import '../widgets/dashboard_streak_card.dart';
import '../widgets/shimmer_card.dart';
import 'subject_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<void> _reload() async {
    final auth = context.read<AuthProvider>();
    final uid = auth.userId ?? 0;
    if (uid <= 0) return;
    await Future.wait([
      context.read<SubjectProvider>().loadForUser(uid),
      context.read<DashboardProvider>().load(uid),
    ]);
  }

  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() async {
      if (!mounted) return;
      await _reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final dash = context.watch<DashboardProvider>();
    final subjects = context.watch<SubjectProvider>();
    final name = auth.user?.name ?? 'Student';
    final dateLine = DateFormat('EEEE, MMM d').format(DateTime.now());
    final uid = auth.userId ?? 0;

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _reload,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${AppStrings.greetingHey} $name! ${AppStrings.greetingWave}',
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text(dateLine, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: AppStrings.notificationsTooltip,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text(AppStrings.noNotificationsYet)),
                        );
                      },
                      icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary, size: 26),
                    ),
                  ],
                ),
              ),
            ),
            if (dash.loading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const ShimmerCard(height: 160, borderRadius: 20),
                    const SizedBox(height: 16),
                    Row(
                      children: const [
                        Expanded(child: ShimmerCard(height: 96, borderRadius: 16)),
                        SizedBox(width: 10),
                        Expanded(child: ShimmerCard(height: 96, borderRadius: 16)),
                        SizedBox(width: 10),
                        Expanded(child: ShimmerCard(height: 96, borderRadius: 16)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const ShimmerCard(height: 22, borderRadius: 8),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 112,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, __) => const SizedBox(
                          width: 132,
                          child: ShimmerCard(height: 112, borderRadius: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const ShimmerCard(height: 120, borderRadius: 16),
                  ]),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    DashboardStreakCard(streakDays: dash.streakDays, last7DaysStudied: dash.last7DaysStudied),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _MiniStatCard(
                          title: AppStrings.statQuestionsPracticed,
                          child: CountUpText(
                            target: dash.totalQuestionsPracticed,
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _MiniStatCard(
                          title: AppStrings.statQuizAccuracy,
                          child: CountUpPercent(
                            target: dash.quizAccuracyPercent,
                            style: const TextStyle(color: AppColors.success, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _MiniStatCard(
                          title: AppStrings.statFlashcardsReviewed,
                          child: CountUpText(
                            target: dash.flashcardsReviewed,
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(AppStrings.yourSubjects, style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 118,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: subjects.subjects.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          if (i == subjects.subjects.length) {
                            return _AddSubjectCard(
                              onTap: () => context.read<HomeNavProvider>().setIndex(1),
                            );
                          }
                          final s = subjects.subjects[i];
                          final accent = AppColors.tryParseHex(s.color);
                          final daysLeft = _daysUntilExam(s.examDate);
                          return _SubjectStripCard(
                            name: s.name,
                            emoji: s.emoji,
                            accent: accent,
                            examDays: daysLeft,
                            onTap: () => Navigator.of(context).push(buildSlideFadeRoute(SubjectDetailScreen(subjectId: s.id))),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(AppStrings.recentActivity, style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    if (dash.recentSessions.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.surface),
                        ),
                        child: Text(AppStrings.noRecentActivity, style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.9))),
                      )
                    else
                      ...dash.recentSessions.map((r) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _RecentSessionTile(row: r),
                          )),
                    const SizedBox(height: 16),
                    Text(AppStrings.examCountdown, style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    _ExamCountdownCard(info: dash.nearestExam),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            if (uid <= 0)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(AppStrings.signInForDashboard, style: TextStyle(color: AppColors.textSecondary)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

int? _daysUntilExam(String? examDateIso) {
  if (examDateIso == null || examDateIso.trim().isEmpty) return null;
  final d = DateTime.tryParse(examDateIso.trim());
  if (d == null) return null;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final e = DateTime(d.year, d.month, d.day);
  return e.difference(today).inDays;
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surface),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w600, height: 1.25),
            ),
            const SizedBox(height: 8),
            FittedBox(fit: BoxFit.scaleDown, child: child),
          ],
        ),
      ),
    );
  }
}

class _AddSubjectCard extends StatelessWidget {
  const _AddSubjectCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 120,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
                child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 28),
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.addSubject,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectStripCard extends StatelessWidget {
  const _SubjectStripCard({
    required this.name,
    required this.emoji,
    required this.accent,
    required this.examDays,
    required this.onTap,
  });

  final String name;
  final String emoji;
  final Color accent;
  final int? examDays;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 138,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border(
              left: BorderSide(color: accent, width: 4),
              top: BorderSide(color: AppColors.surface),
              right: BorderSide(color: AppColors.surface),
              bottom: BorderSide(color: AppColors.surface),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 6),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const Spacer(),
              if (examDays != null)
                Text(
                  examDays! < 0 ? AppStrings.examPassedShort : '$examDays ${AppStrings.daysToExamSuffix}',
                  style: TextStyle(color: examDays! <= 3 ? AppColors.warning : AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                )
              else
                const Text(AppStrings.noExamDateShort, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentSessionTile extends StatelessWidget {
  const _RecentSessionTile({required this.row});

  final RecentQuizSessionRow row;

  @override
  Widget build(BuildContext context) {
    final parsed = DateTime.tryParse(row.createdAtIso);
    final dateStr = parsed != null ? DateFormat('MMM d, yyyy').format(parsed.toLocal()) : '—';
    final pct = row.scorePercent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surface),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.subjectName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(dateStr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(
            '${pct.round()}%',
            style: TextStyle(
              color: pct >= 70 ? AppColors.success : (pct >= 40 ? AppColors.warning : AppColors.error),
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamCountdownCard extends StatelessWidget {
  const _ExamCountdownCard({required this.info});

  final NearestExamInfo? info;

  @override
  Widget build(BuildContext context) {
    if (info == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surface),
        ),
        child: Text(AppStrings.noUpcomingExam, style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.95))),
      );
    }

    final end = DateTime(info!.examDate.year, info!.examDate.month, info!.examDate.day, 23, 59, 59);
    var diff = end.difference(DateTime.now());
    if (diff.isNegative) diff = Duration.zero;
    var totalMins = diff.inMinutes;
    final days = totalMins ~/ (24 * 60);
    totalMins %= (24 * 60);
    final hours = totalMins ~/ 60;
    final minutes = totalMins % 60;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(info!.examLabel, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 17)),
          const SizedBox(height: 4),
          Text(AppStrings.nextExamLabel, style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.9), fontSize: 12)),
          const SizedBox(height: 16),
          Row(
            children: [
              _CountdownUnit(value: days, label: AppStrings.countdownDays),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(':', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w300)),
              ),
              _CountdownUnit(value: hours, label: AppStrings.countdownHours),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(':', style: TextStyle(color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.w300)),
              ),
              _CountdownUnit(value: minutes, label: AppStrings.countdownMinutes),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountdownUnit extends StatelessWidget {
  const _CountdownUnit({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label == AppStrings.countdownDays ? '$value' : '$value'.padLeft(2, '0'),
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: 1),
          ),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

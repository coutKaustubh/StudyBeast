import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/analytics_provider.dart';
import '../providers/auth_provider.dart';
import '../services/gemini_service.dart';
import '../utils/app_page_route.dart';
import '../widgets/shimmer_card.dart';
import 'doubt_solver_screen.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({
    super.key,
    this.subjectId,
    this.subjectName,
    this.materialIds,
  });

  final int? subjectId;
  final String? subjectName;
  final List<int>? materialIds;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().userId ?? 0;
      context.read<AnalyticsProvider>().refresh(
            uid,
            subjectId: widget.subjectId,
            materialIds: widget.materialIds,
          );
    });
  }

  Future<void> _insight() async {
    final uid = context.read<AuthProvider>().userId ?? 0;
    final ap = context.read<AnalyticsProvider>();
    final g = GeminiService();
    if (!g.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.geminiKeyHintBody)));
      return;
    }
    try {
      final json = ap.performanceJsonPayload(uid);
      final line = await g.generateAnalyticsInsight(json);
      ap.setInsight(line);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.aiUnavailable)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final ap = context.watch<AnalyticsProvider>();
    final uid = auth.userId ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.subjectName == null
          ? null
          : AppBar(
              backgroundColor: AppColors.background,
              iconTheme: const IconThemeData(color: AppColors.textPrimary),
              title: Text(
                widget.subjectName!,
                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
              ),
            ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ap.refresh(
            uid,
            subjectId: widget.subjectId,
            materialIds: widget.materialIds,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
            Text(
              widget.subjectName == null ? AppStrings.progressHeading : '${widget.subjectName} analytics',
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _chip(AppStrings.filterWeek, ap.timeFilter == 'week', () {
                  ap.setFilter('week');
                  ap.refresh(uid, subjectId: widget.subjectId, materialIds: widget.materialIds);
                }),
                const SizedBox(width: 8),
                _chip(AppStrings.filterMonth, ap.timeFilter == 'month', () {
                  ap.setFilter('month');
                  ap.refresh(uid, subjectId: widget.subjectId, materialIds: widget.materialIds);
                }),
                const SizedBox(width: 8),
                _chip(AppStrings.filterAll, ap.timeFilter == 'all', () {
                  ap.setFilter('all');
                  ap.refresh(uid, subjectId: widget.subjectId, materialIds: widget.materialIds);
                }),
              ],
            ),
            const SizedBox(height: 20),
            if (ap.loading)
              const ShimmerCard(height: 180, borderRadius: 16)
            else ...[
              SizedBox(
                height: 180,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 44,
                    sections: [
                      PieChartSectionData(
                        value: ap.overallAccuracy <= 0 ? 0.01 : ap.overallAccuracy,
                        color: AppColors.primary,
                        title: '${ap.overallAccuracy.toStringAsFixed(0)}%',
                        radius: 52,
                        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                      PieChartSectionData(
                        value: (100 - ap.overallAccuracy).clamp(0.01, 100),
                        color: AppColors.surface,
                        title: '',
                        radius: 52,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text('Overall accuracy', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 20),
              const Text('Per subject', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, m) {
                            final i = v.toInt();
                            if (i < 0 || i >= ap.subjectPoints.length) return const SizedBox();
                            final n = ap.subjectPoints[i].name;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(n.length > 6 ? '${n.substring(0, 5)}…' : n, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                            );
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    barGroups: [
                      for (var i = 0; i < ap.subjectPoints.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: ap.subjectPoints[i].accuracy.clamp(0, 100),
                              width: 14,
                              borderRadius: BorderRadius.circular(6),
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (ap.bestSubjectName != null)
                ListTile(
                  tileColor: AppColors.card,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  leading: const Icon(Icons.emoji_events_rounded, color: AppColors.warning),
                  title: const Text('Best subject', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                  subtitle: Text(ap.bestSubjectName!, style: const TextStyle(color: AppColors.textSecondary)),
                ),
              if (ap.mostImprovedName != null) ...[
                const SizedBox(height: 8),
                ListTile(
                  tileColor: AppColors.card,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  leading: const Icon(Icons.trending_up_rounded, color: AppColors.success),
                  title: const Text('Most improved', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                  subtitle: Text(ap.mostImprovedName!, style: const TextStyle(color: AppColors.textSecondary)),
                ),
              ],
              const SizedBox(height: 16),
              const Text('Weak topics', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (ap.weakQuestions.isEmpty)
                const Text('No weak spots detected yet — keep quizzing!', style: TextStyle(color: AppColors.textSecondary))
              else
                ...ap.weakQuestions.take(8).map((w) {
                  final q = (w['question_text'] as String?) ?? '';
                  final sub = (w['subject_name'] as String?) ?? '';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        title: Text(
                          q.length > 90 ? '${q.substring(0, 87)}…' : q,
                          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                        ),
                        subtitle: Text(sub, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 16),
              const Text('Study minutes (7 days)', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SizedBox(
                height: 160,
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (var i = 0; i < ap.studyMinutes7.length; i++) FlSpot(i.toDouble(), ap.studyMinutes7[i].toDouble()),
                        ],
                        isCurved: true,
                        color: AppColors.accent,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFFFF6584)]),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('AI insight', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(
                      ap.aiInsight.isEmpty ? 'Tap regenerate for a personalized tip.' : ap.aiInsight,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.95), height: 1.35),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _insight,
                      child: Text(AppStrings.regenerateInsight, style: TextStyle(color: Colors.white.withValues(alpha: 0.95), fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              tileColor: AppColors.card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              leading: const Icon(Icons.psychology_rounded, color: AppColors.accent),
              title: const Text('Doubt solver', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
              subtitle: const Text('Chat with StudyBeast AI', style: TextStyle(color: AppColors.textSecondary)),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
              onTap: () => Navigator.of(context).push(buildSlideFadeRoute(const DoubtSolverScreen())),
            ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool sel, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: sel,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary.withValues(alpha: 0.35),
      checkmarkColor: AppColors.textPrimary,
      labelStyle: TextStyle(color: sel ? AppColors.textPrimary : AppColors.textSecondary, fontWeight: FontWeight.w600),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/home_nav_provider.dart';
import 'account_screen.dart';
import 'analytics_screen.dart';
import 'dashboard_screen.dart';
import 'scan_screen.dart';
import 'subjects_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: false,
      body: Consumer<HomeNavProvider>(
        builder: (context, nav, _) {
          final pages = <Widget>[
            const DashboardScreen(),
            const SubjectsScreen(),
            const ScanScreen(),
            const AnalyticsScreen(),
            const AccountScreen(),
          ];
          return IndexedStack(index: nav.index, children: pages);
        },
      ),
      bottomNavigationBar: const _StudyBeastBottomShell(),
    );
  }
}

class _StudyBeastBottomShell extends StatelessWidget {
  const _StudyBeastBottomShell();

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Consumer<HomeNavProvider>(
      builder: (context, nav, _) {
        return SizedBox(
          height: 88 + bottom,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Material(
                  color: AppColors.card,
                  elevation: 12,
                  shadowColor: Colors.black54,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppColors.surface.withValues(alpha: 0.65)),
                      ),
                    ),
                    padding: EdgeInsets.only(bottom: bottom + 6, top: 10),
                    child: SizedBox(
                      height: 52,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final w = constraints.maxWidth;
                          const slotCount = 5.0;
                          final slotW = w / slotCount;
                          const indicatorW = 36.0;
                          final indicatorLeft = slotW * nav.index + (slotW - indicatorW) / 2;

                          return Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.bottomCenter,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: _NavLabel(
                                      selected: nav.index == 0,
                                      icon: nav.index == 0 ? Icons.dashboard_rounded : Icons.dashboard_outlined,
                                      label: AppStrings.navHome,
                                      onTap: () => nav.setIndex(0),
                                    ),
                                  ),
                                  Expanded(
                                    child: _NavLabel(
                                      selected: nav.index == 1,
                                      icon: nav.index == 1 ? Icons.menu_book_rounded : Icons.menu_book_outlined,
                                      label: AppStrings.navSubjects,
                                      onTap: () => nav.setIndex(1),
                                    ),
                                  ),
                                  const Expanded(child: SizedBox(height: 40)),
                                  Expanded(
                                    child: _NavLabel(
                                      selected: nav.index == 3,
                                      icon: nav.index == 3 ? Icons.bar_chart_rounded : Icons.bar_chart_outlined,
                                      label: AppStrings.navAnalytics,
                                      onTap: () => nav.setIndex(3),
                                    ),
                                  ),
                                  Expanded(
                                    child: _NavLabel(
                                      selected: nav.index == 4,
                                      icon: nav.index == 4 ? Icons.person_rounded : Icons.person_outline,
                                      label: AppStrings.navAccount,
                                      onTap: () => nav.setIndex(4),
                                    ),
                                  ),
                                ],
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                height: 4,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    AnimatedPositioned(
                                      duration: const Duration(milliseconds: 280),
                                      curve: Curves.easeOutCubic,
                                      bottom: 0,
                                      left: indicatorLeft.clamp(0.0, w - indicatorW),
                                      width: indicatorW,
                                      child: Container(
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(3),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primary.withValues(alpha: 0.55),
                                              blurRadius: 8,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 36 + bottom,
                child: _ScanFab(selected: nav.index == 2, onTap: () => nav.setIndex(2)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScanFab extends StatelessWidget {
  const _ScanFab({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: selected ? 10 : 6,
      shadowColor: AppColors.primary.withValues(alpha: 0.5),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Ink(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
            border: Border.all(
              color: selected ? AppColors.textPrimary.withValues(alpha: 0.9) : Colors.transparent,
              width: selected ? 3 : 0,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 30),
        ),
      ),
    );
  }
}

class _NavLabel extends StatelessWidget {
  const _NavLabel({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      splashColor: AppColors.primary.withValues(alpha: 0.12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 11, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

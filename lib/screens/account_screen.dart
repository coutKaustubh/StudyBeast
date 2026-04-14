import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../database/db_helper.dart';
import '../providers/auth_provider.dart';
import '../services/notification_service.dart';
import '../utils/app_page_route.dart';
import '../utils/app_permissions.dart';
import '../widgets/shimmer_card.dart';
import 'login_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _loadingStats = true;
  bool _reminderOn = false;
  int _studyDays = 0;
  int _questionsAttempted = 0;
  int _bestStreak = 0;
  String? _favorite;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final uid = context.read<AuthProvider>().userId ?? 0;
    if (uid <= 0) {
      setState(() => _loadingStats = false);
      return;
    }
    final db = DbHelper.instance;
    final days = await db.countDistinctStudyDays(uid);
    final qs = await db.sumTotalQuestionsPracticed(uid);
    final streak = await db.getMaxHistoricalStreakDays(uid);
    final fav = await db.getFavoriteSubjectByVolume(uid);
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _studyDays = days;
      _questionsAttempted = qs;
      _bestStreak = streak;
      _favorite = fav == null ? null : (fav['name'] as String?);
      _reminderOn = p.getBool(PrefsKeys.reminderEnabled) ?? false;
      _loadingStats = false;
    });
  }

  Color _parseAvatar(String hex) => AppColors.tryParseHex(hex);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final u = auth.user;
    final uid = auth.userId ?? 0;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Account', style: TextStyle(color: AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 40,
            backgroundColor: u == null ? AppColors.surface : _parseAvatar(u.avatarColor),
            child: Text(
              (u?.name.isNotEmpty == true) ? u!.name[0].toUpperCase() : '?',
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 12),
          Text(u?.name ?? 'Guest', style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(u?.email ?? '', style: const TextStyle(color: AppColors.textSecondary)),
          if (u != null) ...[
            const SizedBox(height: 8),
            Text('Member since ${u.createdAt.split('T').first}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: uid <= 0 ? null : () => _editName(context, uid, u?.name ?? ''),
            child: const Text('Edit profile'),
          ),
          const SizedBox(height: 24),
          const Text('Study summary', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (_loadingStats)
            const ShimmerCard(height: 80, borderRadius: 14)
          else
            Material(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _rowStat('Study days', '$_studyDays'),
                    _rowStat('Questions attempted', '$_questionsAttempted'),
                    _rowStat('Best streak (days)', '$_bestStreak'),
                    _rowStat('Favorite subject', _favorite ?? '—'),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          const Text('Account actions', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
          ListTile(
            tileColor: AppColors.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text('Change name', style: TextStyle(color: AppColors.textPrimary)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: uid <= 0 ? null : () => _editName(context, uid, u?.name ?? ''),
          ),
          const SizedBox(height: 8),
          ListTile(
            tileColor: AppColors.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text('Change email', style: TextStyle(color: AppColors.textPrimary)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: uid <= 0 ? null : () => _editEmail(context, uid, u?.email ?? ''),
          ),
          const SizedBox(height: 8),
          ListTile(
            tileColor: AppColors.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text('Change password', style: TextStyle(color: AppColors.textPrimary)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: uid <= 0 ? null : () => _editPassword(context, uid),
          ),
          const SizedBox(height: 8),
          ListTile(
            tileColor: AppColors.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text('Avatar color', style: TextStyle(color: AppColors.textPrimary)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            onTap: uid <= 0 ? null : () => _pickAvatarColor(context, uid),
          ),
          const SizedBox(height: 24),
          const Text('Reminders', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
          SwitchListTile(
            tileColor: AppColors.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text('Daily study reminder', style: TextStyle(color: AppColors.textPrimary)),
            value: _reminderOn,
            activeThumbColor: AppColors.primary,
            onChanged: uid <= 0
                ? null
                : (v) async {
                    if (v) {
                      await AppPermissions.ensureNotifications(context);
                    }
                    final p = await SharedPreferences.getInstance();
                    await p.setBool(PrefsKeys.reminderEnabled, v);
                    if (v) {
                      final h = p.getInt(PrefsKeys.reminderHour) ?? 19;
                      final m = p.getInt(PrefsKeys.reminderMinute) ?? 0;
                      await NotificationService.instance.scheduleDailyStudyReminder(hour: h, minute: m);
                    } else {
                      await NotificationService.instance.cancelDailyReminder();
                    }
                    setState(() => _reminderOn = v);
                  },
          ),
          ListTile(
            tileColor: AppColors.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text('Reminder time', style: TextStyle(color: AppColors.textPrimary)),
            subtitle: const Text('Tap to change', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            onTap: uid <= 0
                ? null
                : () async {
                    final p = await SharedPreferences.getInstance();
                    final init = TimeOfDay(hour: p.getInt(PrefsKeys.reminderHour) ?? 19, minute: p.getInt(PrefsKeys.reminderMinute) ?? 0);
                    final t = await showTimePicker(context: context, initialTime: init);
                    if (t == null) return;
                    await p.setInt(PrefsKeys.reminderHour, t.hour);
                    await p.setInt(PrefsKeys.reminderMinute, t.minute);
                    if (p.getBool(PrefsKeys.reminderEnabled) == true) {
                      await NotificationService.instance.scheduleDailyStudyReminder(hour: t.hour, minute: t.minute);
                    }
                    setState(() => _reminderOn = p.getBool(PrefsKeys.reminderEnabled) ?? false);
                  },
          ),
          const SizedBox(height: 20),
          ListTile(
            tileColor: AppColors.error.withValues(alpha: 0.12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text('Clear all study data', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
            onTap: uid <= 0
                ? null
                : () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        backgroundColor: AppColors.card,
                        title: const Text('Erase all subjects & progress?', style: TextStyle(color: AppColors.textPrimary)),
                        content: const Text('Your account stays. This cannot be undone.', style: TextStyle(color: AppColors.textSecondary)),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Clear')),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      await DbHelper.instance.clearAllUserStudyData(uid);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Study data cleared.')));
                      await _loadStats();
                    }
                  },
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(buildFadeRoute(const LoginScreen()), (r) => false);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }

  static Widget _rowStat(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: AppColors.textSecondary)),
          Text(v, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context, int uid, String current) async {
    final c = TextEditingController(text: current);
    final err = await showDialog<String?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Change name', style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(controller: c, style: const TextStyle(color: AppColors.textPrimary), decoration: const InputDecoration(hintText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final msg = await context.read<AuthProvider>().updateProfileName(uid, c.text);
              if (dialogContext.mounted) Navigator.pop(dialogContext, msg);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (err != null && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
  }

  Future<void> _editEmail(BuildContext context, int uid, String current) async {
    final c = TextEditingController(text: current);
    final err = await showDialog<String?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Change email', style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(controller: c, keyboardType: TextInputType.emailAddress, style: const TextStyle(color: AppColors.textPrimary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final msg = await context.read<AuthProvider>().updateProfileEmail(uid, c.text);
              if (dialogContext.mounted) Navigator.pop(dialogContext, msg);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (err != null && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
  }

  Future<void> _editPassword(BuildContext context, int uid) async {
    final auth = context.read<AuthProvider>();
    final cur = TextEditingController();
    final n1 = TextEditingController();
    final n2 = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Change password', style: TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: cur, obscureText: true, decoration: const InputDecoration(hintText: 'Current'), style: const TextStyle(color: AppColors.textPrimary)),
            TextField(controller: n1, obscureText: true, decoration: const InputDecoration(hintText: 'New'), style: const TextStyle(color: AppColors.textPrimary)),
            TextField(controller: n2, obscureText: true, decoration: const InputDecoration(hintText: 'Confirm'), style: const TextStyle(color: AppColors.textPrimary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (n1.text != n2.text) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(const SnackBar(content: Text('Passwords do not match.')));
                return;
              }
              final msg = await auth.updateProfilePassword(uid, cur.text, n1.text);
              if (!dialogContext.mounted) return;
              if (msg != null) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(SnackBar(content: Text(msg)));
              } else {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAvatarColor(BuildContext context, int uid) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Avatar color', style: TextStyle(color: AppColors.textPrimary)),
        content: Wrap(
          children: kAvatarColorPresets.map((hex) {
            return GestureDetector(
              onTap: () async {
                await context.read<AuthProvider>().updateAvatarColor(uid, hex);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Container(
                margin: const EdgeInsets.all(6),
                width: 36,
                height: 36,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.tryParseHex(hex)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

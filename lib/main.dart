import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'constants.dart';
import 'database/db_helper.dart';
import 'providers/analytics_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/flashcard_provider.dart';
import 'providers/home_nav_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/scan_context_provider.dart';
import 'providers/subject_provider.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();
  try {
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
  } catch (_) {
    tz.setLocalLocation(tz.UTC);
  }
  await NotificationService.instance.init();
  await DbHelper.instance.database;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeNavProvider()),
        ChangeNotifierProvider(create: (_) => ScanContextProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => SubjectProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => FlashcardProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
      ],
      child: const StudyBeastApp(),
    ),
  );
}

class StudyBeastApp extends StatelessWidget {
  const StudyBeastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyBeast',
      debugShowCheckedModeBanner: false,
      theme: buildStudyBeastTheme(),
      home: const SplashScreen(),
    );
  }
}

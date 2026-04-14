import 'package:flutter/material.dart';

/// StudyBeast design tokens — use ONLY these colors in the app UI.
abstract final class AppColors {
  static const Color background = Color(0xFF0A0A0F);
  static const Color card = Color(0xFF12121A);
  static const Color surface = Color(0xFF1A1A28);
  static const Color primary = Color(0xFF6C63FF);
  static const Color accent = Color(0xFFFF6584);
  static const Color success = Color(0xFF43E97B);
  static const Color warning = Color(0xFFF9CA24);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8888AA);
  static const Color error = Color(0xFFFF5252);

  static Color tryParseHex(String? hex, {Color fallback = primary}) {
    if (hex == null || hex.isEmpty) return fallback;
    var h = hex.replaceFirst('#', '');
    if (h.length == 6) h = 'FF$h';
    try {
      return Color(int.parse(h, radix: 16));
    } catch (_) {
      return fallback;
    }
  }
}

ThemeData buildStudyBeastTheme() {
  const scheme = ColorScheme.dark(
    surface: AppColors.surface,
    primary: AppColors.primary,
    secondary: AppColors.accent,
    error: AppColors.error,
    onSurface: AppColors.textPrimary,
    onPrimary: AppColors.textPrimary,
    onSecondary: AppColors.textPrimary,
    onError: AppColors.textPrimary,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: scheme,
    splashColor: AppColors.primary.withValues(alpha: 0.12),
    highlightColor: AppColors.primary.withValues(alpha: 0.08),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppColors.textPrimary),
      bodyMedium: TextStyle(color: AppColors.textPrimary),
      bodySmall: TextStyle(color: AppColors.textSecondary),
      titleLarge: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.surface, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.card,
      indicatorColor: AppColors.primary.withValues(alpha: 0.35),
      labelTextStyle: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600);
        }
        return const TextStyle(color: AppColors.textSecondary, fontSize: 12);
      }),
      iconTheme: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) {
          return const IconThemeData(color: AppColors.primary);
        }
        return const IconThemeData(color: AppColors.textSecondary);
      }),
    ),
  );
}

/// Preset avatar accent colors stored in SQLite (`users.avatar_color`).
const List<String> kAvatarColorPresets = [
  '#6C63FF',
  '#FF6584',
  '#43E97B',
  '#F9CA24',
  '#00D4FF',
  '#FF9F43',
  '#A855F7',
  '#38BDF8',
];

const String kGeminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

/// Model id for `google_generative_ai`.
const String kGeminiModel = 'gemini-2.5-flash';

const String kAppName = 'StudyBeast';

/// Subject picker: emoji grid (20).
const List<String> kSubjectEmojiPicker = [
  '📚', '🧪', '⚛️', '📐', '🧬', '🌍', '📜', '💻',
  '🎨', '🎵', '🏛️', '💰', '🏥', '🔬', '📝', '✏️',
  '🎯', '🚀', '💡', '🧠',
];

/// Subject card left border / accent (8).
const List<String> kSubjectAccentColors = [
  '#6C63FF',
  '#FF6584',
  '#43E97B',
  '#F9CA24',
  '#00D4FF',
  '#FF9F43',
  '#A855F7',
  '#38BDF8',
];

/// User-facing copy — prefer these over raw literals in UI.
abstract final class AppStrings {
  static const String tagline = 'Study Smarter, Not Harder';

  static const String navHome = 'Home';
  static const String navSubjects = 'Subjects';
  static const String navScan = 'Scan';
  static const String navAnalytics = 'Analytics';
  static const String navAccount = 'Account';

  static const String greetingHey = 'Hey';
  static const String greetingWave = '👋';
  static const String streakSubtitle = 'Keep it up! Study today to maintain streak';
  static const String streakDayStreak = 'Day Streak';
  static const String yourSubjects = 'Your Subjects';
  static const String addSubject = 'Add Subject';
  static const String recentActivity = 'Recent Activity';
  static const String examCountdown = 'Exam countdown';
  static const String noUpcomingExam = 'No upcoming exam set';
  static const String noRecentActivity = 'No quiz sessions yet';
  static const String statQuestionsPracticed = 'Questions\nPracticed';
  static const String statQuizAccuracy = 'Quiz\nAccuracy';
  static const String statFlashcardsReviewed = 'Flashcards\nReviewed';

  static const String aiUnavailable = 'AI unavailable, try again';

  static const String notificationsTooltip = 'Notifications';
  static const String noNotificationsYet = 'No new notifications';
  static const String signInForDashboard = 'Sign in to sync your dashboard.';
  static const String nextExamLabel = 'Next exam';
  static const String countdownDays = 'Days';
  static const String countdownHours = 'Hours';
  static const String countdownMinutes = 'Min';
  static const String examPassedShort = 'Exam passed';
  static const String daysToExamSuffix = 'days to exam';
  static const String noExamDateShort = 'No exam date';

  static const String geminiKeyHintTitle = 'Gemini API key';
  static const String geminiKeyHintBody =
      'Pass at build/run time: flutter run --dart-define=GEMINI_API_KEY=YOUR_KEY\nOr use flutter run --dart-define-from-file=.env';

  static const String scanTakePhoto = '📸 Take Photo';
  static const String scanUpload = '📁 Upload Image';
  static const String scanTypeText = '✏️ Type Text';
  static const String analyzeWithAi = 'Analyze with AI';
  static const String geminiReading = 'LLM is reading your notes...';
  static const String extractedText = 'Extracted text';
  static const String generateCta = 'Generate Questions & Flashcards';
  static const String selectSubject = 'Subject';
  static const String successSaved = 'Saved to your library!';

  static const String quizSettingsTitle = 'Quiz settings';
  static const String startQuiz = 'Start Quiz';
  static const String nextQuestion = 'Next Question';
  static const String finishQuiz = 'See results';
  static const String reviewAnswers = 'Review answers';
  static const String tryAgain = 'Try again';
  static const String backToSubject = 'Back to subject';

  static const String doubtHint = 'Ask anything about your syllabus...';
  static const String send = 'Send';
  static const String explainDifferently = 'Explain differently';
  static const String giveExample = 'Give example';

  static const String progressHeading = 'Your Progress';
  static const String filterWeek = 'This Week';
  static const String filterMonth = 'This Month';
  static const String filterAll = 'All Time';
  static const String regenerateInsight = 'Regenerate';

  static const String permissionCameraDenied = 'Camera permission is required to take photos.';
  static const String permissionPhotosDenied = 'Photos permission is needed to pick images.';
  static const String permissionNotifyDenied = 'Enable notifications for study reminders.';

  static const String typeNotesFirst = 'Type some notes first.';
  static const String pickSubjectFirst = 'Pick a subject.';
  static const String noStudyText = 'No study text yet.';
  static const String pickQuestionType = 'Pick at least one question type.';
  static const String noQuestionsReturned = 'No questions returned. Try again.';
}

abstract final class PrefsKeys {
  static const String reminderEnabled = 'reminder_enabled';
  static const String reminderHour = 'reminder_hour';
  static const String reminderMinute = 'reminder_minute';
}

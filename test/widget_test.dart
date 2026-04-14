import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:studybeast/main.dart';
import 'package:studybeast/providers/analytics_provider.dart';
import 'package:studybeast/providers/auth_provider.dart';
import 'package:studybeast/providers/flashcard_provider.dart';
import 'package:studybeast/providers/quiz_provider.dart';
import 'package:studybeast/providers/subject_provider.dart';
void main() {
  testWidgets('Splash shows branding', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => SubjectProvider()),
          ChangeNotifierProvider(create: (_) => QuizProvider()),
          ChangeNotifierProvider(create: (_) => FlashcardProvider()),
          ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
        ],
        child: const StudyBeastApp(),
      ),
    );
    await tester.pump();
    expect(find.text('StudyBeast'), findsOneWidget);
    expect(find.text('Study Smarter, Not Harder'), findsOneWidget);
  });
}

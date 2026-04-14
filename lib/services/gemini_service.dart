import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../constants.dart';

/// All Gemini calls for StudyBeast. Configure API key via:
/// - `flutter run --dart-define=GEMINI_API_KEY=your_key_here`
/// - or set [kGeminiApiKey] default in `lib/constants.dart` (not recommended for production).
class GeminiService {
  GeminiService({String? apiKey}) : _apiKey = apiKey ?? kGeminiApiKey;

  final String _apiKey;

  bool get isConfigured => _apiKey.isNotEmpty;

  GenerativeModel? get _textModel {
    if (!isConfigured) return null;
    return GenerativeModel(model: kGeminiModel, apiKey: _apiKey);
  }

  GenerativeModel? get _visionModel {
    if (!isConfigured) return null;
    return GenerativeModel(model: kGeminiModel, apiKey: _apiKey);
  }

  static String _stripCodeFence(String raw) {
    var s = raw.trim();
    if (s.startsWith('```')) {
      final firstNl = s.indexOf('\n');
      if (firstNl != -1) s = s.substring(firstNl + 1);
      final end = s.lastIndexOf('```');
      if (end != -1) s = s.substring(0, end).trim();
    }
    return s;
  }

  /// Vision: extract plain text from a study image (JPEG/PNG bytes).
  Future<String> extractTextFromImage({
    required List<int> imageBytes,
    required String mimeType,
  }) async {
    final model = _visionModel;
    if (model == null) throw StateError('no_api_key');
    const prompt = '''
Extract all text from this image of study notes or textbook page.
Return only the raw text content, preserve structure and headings.
If handwritten, do your best to read it accurately.''';
    final content = [
      Content.multi([
        TextPart(prompt),
        DataPart(mimeType, Uint8List.fromList(imageBytes)),
      ]),
    ];
    try {
      final res = await model.generateContent(content);
      return res.text?.trim() ?? '';
    } catch (e, st) {
      debugPrint('extractTextFromImage: $e\n$st');
      rethrow;
    }
  }

  /// Returns parsed JSON map with keys `questions` and `flashcards` (lists).
  Future<Map<String, dynamic>> generateQuestionsAndFlashcards({
    required String materialText,
    required int count,
    required String difficulty,
    required List<String> types,
  }) async {
    final model = _textModel;
    if (model == null) throw StateError('no_api_key');
    final typeStr = types.join(', ');
    final prompt = '''
You are an exam question generator for Indian students.
Based on this study material, generate exactly $count questions.
Material:
$materialText

Difficulty: $difficulty
Generate these types: $typeStr

Respond in this exact JSON only, no extra text, no markdown fences:
{"questions":[{"question_text":"","type":"mcq","option_a":"","option_b":"","option_c":"","option_d":"","correct_answer":"A","difficulty":"easy"}],"flashcards":[{"front":"","back":""}]}
''';
    try {
      final res = await model.generateContent([Content.text(prompt)]);
      final raw = res.text?.trim() ?? '';
      final cleaned = _stripCodeFence(raw);
      final decoded = jsonDecode(cleaned);
      if (decoded is! Map<String, dynamic>) {
        throw FormatException('Expected JSON object');
      }
      return decoded;
    } catch (e, st) {
      debugPrint('generateQuestionsAndFlashcards: $e\n$st');
      rethrow;
    }
  }

  /// Full conversation as context in one prompt (reliable with Gemini 1.5).
  Future<String> solveDoubt({
    required List<Map<String, String>> messages,
    String? subjectContext,
  }) async {
    final model = _textModel;
    if (model == null) throw StateError('no_api_key');
    final buf = StringBuffer();
    buf.writeln('You are StudyBeast AI, a friendly tutor for Indian students.');
    buf.writeln('Explain in simple English or Hinglish. Use India-relevant examples when helpful.');
    buf.writeln('Subject context: ${subjectContext ?? 'general'}');
    buf.writeln('\nConversation:\n');
    for (final m in messages) {
      buf.writeln('${m['role']}: ${m['text']}');
    }
    buf.writeln('\nReply as the assistant to the last user message.');
    try {
      final res = await model.generateContent([Content.text(buf.toString())]);
      return res.text?.trim() ?? '';
    } catch (e, st) {
      debugPrint('solveDoubt: $e\n$st');
      rethrow;
    }
  }

  Future<String> generateAnalyticsInsight(String performanceJson) async {
    final model = _textModel;
    if (model == null) throw StateError('no_api_key');
    final prompt = '''
You are a study coach analyzing a student's performance data.
Data: $performanceJson
Give ONE specific, actionable insight in 2 sentences max.
Be encouraging but honest. Focus on patterns in the data.''';
    try {
      final res = await model.generateContent([Content.text(prompt)]);
      return res.text?.trim() ?? '';
    } catch (e, st) {
      debugPrint('generateAnalyticsInsight: $e\n$st');
      rethrow;
    }
  }

  Future<String> generateMotivationalMessage({required int score, required int total, required double accuracyPercent}) async {
    final model = _textModel;
    if (model == null) throw StateError('no_api_key');
    final prompt = '''
The student scored $score out of $total (${accuracyPercent.toStringAsFixed(0)}% accuracy) on a quiz.
Write ONE short motivational sentence (max 25 words).''';
    try {
      final res = await model.generateContent([Content.text(prompt)]);
      return res.text?.trim() ?? '';
    } catch (e, st) {
      debugPrint('generateMotivationalMessage: $e\n$st');
      rethrow;
    }
  }

  /// Legacy helper used by older stubs.
  Future<String> askTutor(String prompt) async {
    try {
      final model = _textModel;
      if (model == null) return '';
      final res = await model.generateContent([Content.text(prompt)]);
      return res.text?.trim() ?? '';
    } catch (_) {
      return '';
    }
  }
}

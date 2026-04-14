import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../database/db_helper.dart';
import '../providers/auth_provider.dart';
import '../providers/scan_context_provider.dart';
import '../providers/subject_provider.dart';
import '../services/gemini_service.dart';
import '../utils/app_page_route.dart';
import '../utils/app_permissions.dart';
import '../widgets/shimmer_card.dart';
import 'subject_detail_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _typed = TextEditingController();
  final _gemini = GeminiService();
  XFile? _image;
  String _extracted = '';
  bool _busyExtract = false;
  bool _busyGen = false;
  int? _subjectId;
  bool _mcq = true;
  bool _tf = true;
  bool _fib = true;
  String _difficulty = 'mixed';
  double _qCount = 10;
  bool _loadedPreset = false;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedPreset) return;
    _loadedPreset = true;
    final preset = context.read<ScanContextProvider>().takePresetSubject();
    if (preset != null) setState(() => _subjectId = preset);
  }

  List<String> get _selectedTypes {
    final t = <String>[];
    if (_mcq) t.add('mcq');
    if (_tf) t.add('truefalse');
    if (_fib) t.add('fillinblank');
    return t.isEmpty ? ['mcq'] : t;
  }

  Future<void> _pickCamera() async {
    if (!await AppPermissions.ensureCamera(context)) return;
    final p = ImagePicker();
    final f = await p.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (f != null) setState(() => _image = f);
  }

  Future<void> _pickGallery() async {
    if (!await AppPermissions.ensurePhotos(context)) return;
    final p = ImagePicker();
    final f = await p.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (f != null) setState(() => _image = f);
  }

  String _mimeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    return 'image/jpeg';
  }

  Future<void> _analyzeImage() async {
    if (_image == null) return;
    if (!_gemini.isConfigured) {
      _toast(AppStrings.geminiKeyHintBody);
      return;
    }
    setState(() => _busyExtract = true);
    try {
      final bytes = await _image!.readAsBytes();
      final text = await _gemini.extractTextFromImage(
        imageBytes: bytes,
        mimeType: _mimeForPath(_image!.path),
      );
      setState(() => _extracted = text.trim());
    } catch (_) {
      _toast(AppStrings.aiUnavailable);
    } finally {
      if (mounted) setState(() => _busyExtract = false);
    }
  }

  Future<void> _analyzeTyped() async {
    final t = _typed.text.trim();
    if (t.isEmpty) {
      _toast(AppStrings.typeNotesFirst);
      return;
    }
    setState(() {
      _extracted = t;
      _image = null;
    });
  }

  Future<void> _generate() async {
    final uid = context.read<AuthProvider>().userId ?? 0;
    if (uid <= 0) return;
    if (_subjectId == null) {
      _toast(AppStrings.pickSubjectFirst);
      return;
    }
    final text = _extracted.trim();
    if (text.isEmpty) {
      _toast(AppStrings.noStudyText);
      return;
    }
    if (!_gemini.isConfigured) {
      _toast(AppStrings.geminiKeyHintBody);
      return;
    }
    if (!_mcq && !_tf && !_fib) {
      _toast(AppStrings.pickQuestionType);
      return;
    }
    setState(() => _busyGen = true);
    try {
      final n = _qCount.round().clamp(5, 30);
      final data = await _gemini.generateQuestionsAndFlashcards(
        materialText: text,
        count: n,
        difficulty: _difficulty,
        types: _selectedTypes,
      );
      final qRows = _mapQuestions(data['questions']);
      final fRows = _mapFlashcards(data['flashcards']);
      if (qRows.isEmpty && fRows.isEmpty) {
        _toast(AppStrings.noQuestionsReturned);
        return;
      }
      final title = text.split('\n').firstWhere((e) => e.trim().isNotEmpty, orElse: () => 'Study note').trim();
      final shortTitle = title.length > 48 ? '${title.substring(0, 45)}…' : title;
      await DbHelper.instance.insertMaterialWithQuestionsAndFlashcards(
        userId: uid,
        subjectId: _subjectId!,
        title: shortTitle,
        rawText: text,
        imagePath: _image?.path,
        questionRows: qRows,
        flashcardRows: fRows,
      );
      if (!mounted) return;
      _toast(AppStrings.successSaved);
      Navigator.of(context).push(buildSlideFadeRoute(SubjectDetailScreen(subjectId: _subjectId!)));
    } catch (_) {
      _toast(AppStrings.aiUnavailable);
    } finally {
      if (mounted) setState(() => _busyGen = false);
    }
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  static List<Map<String, Object?>> _mapQuestions(dynamic raw) {
    if (raw is! List) return [];
    final out = <Map<String, Object?>>[];
    for (final e in raw) {
      if (e is! Map) continue;
      final m = Map<String, dynamic>.from(e);
      final t = (m['type'] ?? 'mcq').toString().toLowerCase();
      final norm = t.contains('true') ? 'truefalse' : (t.contains('fill') ? 'fillinblank' : 'mcq');
      out.add({
        'question_text': m['question_text']?.toString() ?? '',
        'option_a': m['option_a']?.toString() ?? '',
        'option_b': m['option_b']?.toString() ?? '',
        'option_c': m['option_c']?.toString() ?? '',
        'option_d': m['option_d']?.toString() ?? '',
        'correct_answer': m['correct_answer']?.toString() ?? 'A',
        'question_type': norm,
        'difficulty': (m['difficulty'] ?? 'medium').toString().toLowerCase(),
      });
    }
    return out;
  }

  static List<Map<String, Object?>> _mapFlashcards(dynamic raw) {
    if (raw is! List) return [];
    final out = <Map<String, Object?>>[];
    for (final e in raw) {
      if (e is! Map) continue;
      final m = Map<String, dynamic>.from(e);
      out.add({
        'front_text': m['front']?.toString() ?? '',
        'back_text': m['back']?.toString() ?? '',
      });
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final subjects = context.watch<SubjectProvider>();
    final uid = auth.userId ?? 0;

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => subjects.loadForUser(uid),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            Row(
              children: [
                Expanded(child: _topChip(AppStrings.scanTakePhoto, Icons.camera_alt_rounded, _pickCamera)),
                const SizedBox(width: 8),
                Expanded(child: _topChip(AppStrings.scanUpload, Icons.photo_library_outlined, _pickGallery)),
              ],
            ),
            const SizedBox(height: 8),
            _topChip(AppStrings.scanTypeText, Icons.keyboard_alt_outlined, () {
              FocusScope.of(context).requestFocus(FocusNode());
            }),
            const SizedBox(height: 8),
            TextField(
              controller: _typed,
              maxLines: 4,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Paste or type notes here, then tap below',
                hintStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busyExtract || _busyGen ? null : _analyzeTyped,
                child: const Text('Use typed text'),
              ),
            ),
            if (_image != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: FutureBuilder(
                  future: _image!.readAsBytes(),
                  builder: (context, snap) {
                    if (!snap.hasData) return const ShimmerCard(height: 220, borderRadius: 16);
                    return Image.memory(snap.data!, fit: BoxFit.cover);
                  },
                ),
              ),
            ],
            if (_image != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: FilledButton.icon(
                  onPressed: _busyExtract ? null : _analyzeImage,
                  icon: _busyExtract
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.auto_awesome),
                  label: Text(AppStrings.analyzeWithAi),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14)),
                ),
              ),
            if (_busyExtract)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
                    SizedBox(width: 12),
                    Expanded(child: Text(AppStrings.geminiReading, style: TextStyle(color: AppColors.textSecondary))),
                  ],
                ),
              ),
            if (_extracted.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(AppStrings.extractedText, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.surface),
                ),
                child: SingleChildScrollView(child: Text(_extracted, style: const TextStyle(color: AppColors.textPrimary, height: 1.35))),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _subjectId != null && subjects.subjects.any((s) => s.id == _subjectId) ? _subjectId : null,
                dropdownColor: AppColors.card,
                decoration: const InputDecoration(labelText: 'Subject'),
                items: subjects.subjects
                    .map((s) => DropdownMenuItem(value: s.id, child: Text('${s.emoji} ${s.name}', style: const TextStyle(color: AppColors.textPrimary))))
                    .toList(),
                onChanged: (v) => setState(() => _subjectId = v),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('MCQ'),
                    selected: _mcq,
                    onSelected: (v) => setState(() => _mcq = v),
                  ),
                  FilterChip(
                    label: const Text('True/False'),
                    selected: _tf,
                    onSelected: (v) => setState(() => _tf = v),
                  ),
                  FilterChip(
                    label: const Text('Fill blank'),
                    selected: _fib,
                    onSelected: (v) => setState(() => _fib = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Difficulty', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Wrap(
                spacing: 8,
                children: ['easy', 'medium', 'hard', 'mixed'].map((d) {
                  return ChoiceChip(
                    label: Text(d),
                    selected: _difficulty == d,
                    onSelected: (_) => setState(() => _difficulty = d),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text('Questions: ${_qCount.round()}', style: const TextStyle(color: AppColors.textSecondary)),
              Slider(
                value: _qCount,
                min: 5,
                max: 30,
                divisions: 25,
                label: '${_qCount.round()}',
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _qCount = v),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _busyGen ? null : _generate,
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size.fromHeight(48)),
                child: _busyGen
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(AppStrings.generateCta),
              ),
            ],
            if (!_gemini.isConfigured) ...[
              const SizedBox(height: 24),
              Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  title: Text(AppStrings.geminiKeyHintTitle, style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w700)),
                  subtitle: Text(AppStrings.geminiKeyHintBody, style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.95), height: 1.35)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _topChip(String label, IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 6),
              Flexible(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 12))),
            ],
          ),
        ),
      ),
    );
  }
}

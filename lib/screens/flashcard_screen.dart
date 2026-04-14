import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/flashcard_provider.dart';
import '../widgets/flashcard_widget.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
    this.materialIds,
  });

  final int subjectId;
  final String subjectName;
  final List<int>? materialIds;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  final FlashcardFlipController _flip = FlashcardFlipController();
  double _dragDx = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FlashcardProvider>().loadDeck(widget.subjectId, materialIds: widget.materialIds);
    });
  }

  @override
  Widget build(BuildContext context) {
    final fp = context.watch<FlashcardProvider>();
    final c = fp.current;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.subjectName, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
            Text('${fp.cursor.clamp(0, fp.total)}/${fp.total}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          TextButton(onPressed: _flip.flip, child: const Text('Flip', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700))),
        ],
      ),
      body: fp.total == 0
          ? const Center(child: Text('No flashcards yet. Generate from Scan.', style: TextStyle(color: AppColors.textSecondary)))
          : fp.isFinished
              ? _summary(context, fp)
              : Column(
                  children: [
                    LinearProgressIndicator(
                      value: fp.total == 0 ? 0 : (fp.cursor / fp.total).clamp(0, 1),
                      minHeight: 3,
                      backgroundColor: AppColors.surface,
                      color: AppColors.primary,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: GestureDetector(
                          onHorizontalDragUpdate: (d) => setState(() => _dragDx += d.delta.dx),
                          onHorizontalDragEnd: (_) async {
                            if (_dragDx > 60 && c != null) {
                              await fp.markKnown(c.id);
                            } else if (_dragDx < -60 && c != null) {
                              await fp.markUnknown(c.id);
                            }
                            setState(() => _dragDx = 0);
                          },
                          child: Column(
                            children: [
                              if (c != null)
                                FlashcardWidget(
                                  key: ValueKey(c.id),
                                  controller: _flip,
                                  front: c.frontText,
                                  back: c.backText,
                                ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: c == null ? null : () => fp.markUnknown(c.id),
                                      style: FilledButton.styleFrom(backgroundColor: AppColors.error),
                                      child: const Text("❌ Don't know"),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: c == null ? null : () => fp.markKnown(c.id),
                                      style: FilledButton.styleFrom(backgroundColor: AppColors.success),
                                      child: const Text('✅ Know'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text('Swipe ← don\'t know · know →', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _summary(BuildContext context, FlashcardProvider fp) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Known: ${fp.knownSession} · Review: ${fp.unknownSession}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => fp.retryUnknownOnly(widget.subjectId, materialIds: widget.materialIds),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Retry unknown cards'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../constants.dart';
import '../models/question_model.dart';
import 'animated_card.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    this.selected,
    this.onSelect,
  });

  final QuestionModel question;
  final String? selected;
  final void Function(String letter)? onSelect;

  @override
  Widget build(BuildContext context) {
    final opts = [
      ('A', question.optionA),
      ('B', question.optionB),
      ('C', question.optionC),
      ('D', question.optionD),
    ];
    return AnimatedCard(
      onTap: null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question.questionText, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, height: 1.35)),
          const SizedBox(height: 16),
          ...opts.map((e) {
            final letter = e.$1;
            final text = e.$2;
            final isOn = selected == letter;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: isOn ? AppColors.primary.withValues(alpha: 0.2) : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onSelect == null ? null : () => onSelect!(letter),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Text(
                          letter,
                          style: TextStyle(
                            color: isOn ? AppColors.primary : AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(text, style: const TextStyle(color: AppColors.textPrimary))),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

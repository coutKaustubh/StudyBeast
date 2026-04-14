import 'package:flutter/material.dart';

import '../constants.dart';
import '../models/subject_model.dart';
import 'animated_card.dart';

class SubjectCard extends StatelessWidget {
  const SubjectCard({super.key, required this.subject, this.onTap});

  final SubjectModel subject;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Color chip;
    try {
      chip = Color(int.parse(subject.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      chip = AppColors.primary;
    }
    return AnimatedCard(
      onTap: onTap,
      child: Row(
        children: [
          Text(subject.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                if (subject.examDate != null && subject.examDate!.isNotEmpty)
                  Text('Exam: ${subject.examDate}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Container(
            width: 10,
            height: 36,
            decoration: BoxDecoration(
              color: chip,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }
}

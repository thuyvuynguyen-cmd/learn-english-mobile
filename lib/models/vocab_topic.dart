import 'package:flutter/material.dart';

class VocabTopic {
  final Object id;
  final String title;
  final String titleVi;
  final String emoji;
  final Color iconBg;
  final String selectedLevel;

  const VocabTopic({
    required this.id,
    required this.title,
    required this.titleVi,
    required this.emoji,
    required this.iconBg,
    this.selectedLevel = 'Intermediate',
  });

  VocabTopic withLevel(String level) => VocabTopic(
        id: id,
        title: title,
        titleVi: titleVi,
        emoji: emoji,
        iconBg: iconBg,
        selectedLevel: level,
      );

  Map<String, dynamic> toRequestJson() => {
        'title': title,
        'titleVi': titleVi,
        'selectedLevel': selectedLevel,
      };
}

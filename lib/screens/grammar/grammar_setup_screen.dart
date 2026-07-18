import 'package:flutter/material.dart';

import '../../data/grammar_topics.dart';
import '../../models/grammar_question.dart';
import 'grammar_exercise_screen.dart';

/// Port of the `SetupScreen` component inside `src/pages/GrammarPage.jsx`.
class GrammarSetupScreen extends StatefulWidget {
  const GrammarSetupScreen({super.key});

  @override
  State<GrammarSetupScreen> createState() => _GrammarSetupScreenState();
}

class _GrammarSetupScreenState extends State<GrammarSetupScreen> {
  String _topicId = 'random';
  ExerciseTypeId _exerciseType = ExerciseTypeId.fillBlank;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text('Luyện Grammar', style: TextStyle(color: Colors.black87)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('DẠNG BÀI TẬP',
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
          const SizedBox(height: 10),
          for (final type in exerciseTypes) ...[
            _TypeOption(
              meta: type,
              selected: _exerciseType == type.id,
              onTap: () => setState(() => _exerciseType = type.id),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          Text('CHỦ ĐIỂM NGỮ PHÁP',
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: grammarTopics.map((t) {
              final selected = _topicId == t.id;
              return ChoiceChip(
                label: Text('${t.emoji} ${t.label}'),
                selected: selected,
                onSelected: (_) => setState(() => _topicId = t.id),
                selectedColor: Colors.indigo.shade600,
                labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black87, fontSize: 12),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => GrammarExerciseScreen(
                    exerciseType: _exerciseType,
                    topicId: _topicId,
                  ),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Bắt đầu luyện tập →',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  final ExerciseTypeMeta meta;
  final bool selected;
  final VoidCallback onTap;

  const _TypeOption({required this.meta, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.blue.shade50 : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: selected ? Colors.blue.shade300 : Colors.grey.shade200, width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? Colors.blue.shade100 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(meta.emoji, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meta.label,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: selected ? Colors.blue.shade700 : Colors.black87)),
                    Text(meta.desc,
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: Colors.blue.shade600, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

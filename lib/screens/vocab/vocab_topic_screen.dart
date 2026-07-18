import 'package:flutter/material.dart';

import '../../data/vocabulary_topics.dart';
import '../../models/vocab_topic.dart';
import 'vocab_detail_screen.dart';

/// Port of `src/components/VocabSuggestion.jsx`.
class VocabTopicScreen extends StatefulWidget {
  const VocabTopicScreen({super.key});

  @override
  State<VocabTopicScreen> createState() => _VocabTopicScreenState();
}

class _VocabTopicScreenState extends State<VocabTopicScreen> {
  String _selectedLevel = 'Intermediate';
  Object? _activeTopicId;
  final _customCtrl = TextEditingController();

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  void _openTopic(VocabTopic topic) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VocabDetailScreen(topic: topic)),
    );
  }

  void _submitCustom() {
    final title = _customCtrl.text.trim();
    if (title.isEmpty) return;
    _openTopic(VocabTopic(
      id: 'custom',
      title: title,
      titleVi: title,
      emoji: '✏️',
      iconBg: Colors.grey.shade100,
      selectedLevel: _selectedLevel,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text('Từ vựng', style: TextStyle(color: Colors.black87)),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Chọn cấp độ',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: vocabLevels.map((lv) {
              final (id, label, emoji) = lv;
              final selected = _selectedLevel == id;
              return ChoiceChip(
                label: Text('$emoji $label'),
                selected: selected,
                onSelected: (_) => setState(() => _selectedLevel = id),
                selectedColor: Colors.blue.shade600,
                labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text('Chọn chủ đề',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: vocabularyTopics.map((topic) {
              final selected = _activeTopicId == topic.id;
              return GestureDetector(
                onTap: () => setState(
                    () => _activeTopicId = selected ? null : topic.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? Colors.blue.shade50 : topic.iconBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: selected ? Colors.blue.shade400 : Colors.transparent),
                  ),
                  child: Column(
                    children: [
                      Text(topic.emoji, style: const TextStyle(fontSize: 20)),
                      const SizedBox(height: 4),
                      Text(topic.titleVi,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (_activeTopicId != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final topic = vocabularyTopics
                      .firstWhere((t) => t.id == _activeTopicId)
                      .withLevel(_selectedLevel);
                  _openTopic(topic);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Bắt đầu học →'),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: Divider(color: Colors.grey.shade200)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('hoặc nhập chủ đề riêng',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
            ),
            Expanded(child: Divider(color: Colors.grey.shade200)),
          ]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customCtrl,
                  maxLength: 30,
                  onSubmitted: (_) => _submitCustom(),
                  decoration: InputDecoration(
                    hintText: 'Ví dụ: Coffee, Space, Korean Drama...',
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _submitCustom,
                icon: const Icon(Icons.arrow_forward),
                style: IconButton.styleFrom(backgroundColor: Colors.blue.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

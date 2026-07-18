import 'package:flutter/material.dart';

import '../models/vocab_word.dart';

const Map<String, (String, Color)> _typeConfig = {
  'noun': ('Danh từ', Colors.blue),
  'verb': ('Động từ', Colors.green),
  'adjective': ('Tính từ', Colors.deepPurple),
  'adverb': ('Trạng từ', Colors.orange),
  'phrase': ('Cụm từ', Colors.pink),
  'idiom': ('Thành ngữ', Colors.amber),
};

/// Port of `src/components/WordCard.jsx`, without the mic pronunciation
/// practice sub-feature (out of scope for this app).
class WordCard extends StatelessWidget {
  final VocabWord word;
  final bool isSaved;
  final bool saving;
  final bool speaking;
  final bool speakingExample;
  final VoidCallback onSpeakWord;
  final VoidCallback onSpeakExample;
  final VoidCallback onSave;

  const WordCard({
    super.key,
    required this.word,
    required this.isSaved,
    required this.saving,
    required this.speaking,
    required this.speakingExample,
    required this.onSpeakWord,
    required this.onSpeakExample,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final cfg = _typeConfig[word.type] ?? ('Từ vựng', Colors.grey);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: cfg.$2.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(cfg.$1,
                    style: TextStyle(
                        color: cfg.$2, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              GestureDetector(
                onTap: (saving || isSaved) ? null : onSave,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSaved ? Colors.deepPurple.shade50 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (saving)
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_add_outlined,
                          size: 14,
                          color: isSaved ? Colors.deepPurple : Colors.grey.shade500,
                        ),
                      const SizedBox(width: 4),
                      Text(
                        isSaved ? 'Đã lưu' : 'Lưu',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSaved ? Colors.deepPurple : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  word.word,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: speaking ? null : onSpeakWord,
                icon: speaking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.volume_up_outlined),
                color: Colors.grey.shade500,
              ),
            ],
          ),
          if (word.ipa.isNotEmpty)
            Text(word.ipa,
                style: TextStyle(color: Colors.blue.shade300, fontFamily: 'monospace')),
          const SizedBox(height: 4),
          Text(word.meaning, style: TextStyle(color: Colors.grey.shade600)),
          if (word.example.isNotEmpty) ...[
            const Divider(height: 24),
            Text('Ví dụ', style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text('"${word.example}"',
                      style: const TextStyle(fontStyle: FontStyle.italic)),
                ),
                IconButton(
                  onPressed: speakingExample ? null : onSpeakExample,
                  icon: speakingExample
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.volume_up_outlined),
                  color: Colors.grey.shade500,
                ),
              ],
            ),
            if (word.exampleMeaning.isNotEmpty)
              Text(word.exampleMeaning,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
          ],
        ],
      ),
    );
  }
}

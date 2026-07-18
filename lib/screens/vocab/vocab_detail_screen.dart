import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/vocab_topic.dart';
import '../../providers/tts_provider.dart';
import '../../providers/vocab_provider.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/word_card.dart';

/// Port of `src/pages/VocabDetail.jsx`.
class VocabDetailScreen extends ConsumerStatefulWidget {
  final VocabTopic topic;

  const VocabDetailScreen({super.key, required this.topic});

  @override
  ConsumerState<VocabDetailScreen> createState() => _VocabDetailScreenState();
}

class _VocabDetailScreenState extends ConsumerState<VocabDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(vocabControllerProvider.notifier).fetchVocab(widget.topic),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vocabControllerProvider);
    final tts = ref.watch(ttsControllerProvider);
    final vocabNotifier = ref.read(vocabControllerProvider.notifier);
    final ttsNotifier = ref.read(ttsControllerProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Row(
          children: [
            Text(widget.topic.emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(widget.topic.titleVi,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black87, fontSize: 15)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: state.loading
                ? null
                : () => vocabNotifier.fetchVocab(widget.topic),
            icon: const Icon(Icons.refresh, color: Colors.blue),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (tts.limitError != null) ...[
            ErrorBanner(message: tts.limitError!, amber: true),
            const SizedBox(height: 12),
          ],
          if (state.loading) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: LoadingView(label: 'Đang gợi ý từ vựng...'),
            ),
          ] else if (state.error != null) ...[
            ErrorBanner(
              message: state.error!,
              onRetry: () => vocabNotifier.fetchVocab(widget.topic),
            ),
          ] else
            for (final word in state.words) ...[
              WordCard(
                word: word,
                isSaved: state.savedWords.contains(word.word),
                saving: state.savingWord == word.word,
                speaking: tts.loadingText == word.word,
                speakingExample: tts.loadingText == word.example,
                onSpeakWord: () => ttsNotifier.speak(word.word),
                onSpeakExample: () => ttsNotifier.speak(word.example),
                onSave: () => vocabNotifier.saveWord(word),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

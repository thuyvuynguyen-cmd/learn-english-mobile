import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/supabase_client.dart';
import '../models/vocab_topic.dart';
import '../models/vocab_word.dart';
import 'auth_provider.dart';

const _unset = Object();

class VocabState {
  final List<VocabWord> words;
  final bool loading;
  final String? error;
  final Set<String> savedWords;
  final String? savingWord;

  const VocabState({
    this.words = const [],
    this.loading = false,
    this.error,
    this.savedWords = const {},
    this.savingWord,
  });

  VocabState copyWith({
    List<VocabWord>? words,
    bool? loading,
    Object? error = _unset,
    Set<String>? savedWords,
    Object? savingWord = _unset,
  }) {
    return VocabState(
      words: words ?? this.words,
      loading: loading ?? this.loading,
      error: identical(error, _unset) ? this.error : error as String?,
      savedWords: savedWords ?? this.savedWords,
      savingWord:
          identical(savingWord, _unset) ? this.savingWord : savingWord as String?,
    );
  }
}

/// Port of `src/hooks/useVocab.js` (`useOVocab`).
class VocabController extends StateNotifier<VocabState> {
  VocabController(this.ref) : super(const VocabState());

  final Ref ref;

  Future<void> fetchVocab(VocabTopic topic) async {
    final auth = ref.read(authControllerProvider).value;
    final profile = auth?.profile;
    final limits = auth?.limits;
    if (profile != null && limits != null) {
      final used = profile.generateUsedCount;
      final max = limits.maxGenerateCalls;
      if (max != null && used >= max) {
        state = state.copyWith(
          error: 'Bạn đã dùng hết $max lượt tạo nội dung. Nâng cấp tài khoản để tiếp tục.',
        );
        return;
      }
    }

    state = state.copyWith(loading: true, error: null, words: [], savedWords: {});

    try {
      final savedRows =
          await supabase.from('word_progress').select('word').limit(100);
      final excludeWords =
          savedRows.map((r) => r['word'] as String).toList(growable: false);

      final res = await supabase.functions.invoke('generate-vocab', body: {
        'topic': topic.toRequestJson(),
        'excludeWords': excludeWords,
      });

      final data = res.data as Map<String, dynamic>?;
      final list = (data?['words'] as List?) ?? [];
      if (list.isEmpty) throw Exception('Không nhận được nội dung từ server.');

      final words = list
          .map((w) => VocabWord.fromJson(w as Map<String, dynamic>))
          .toList();
      state = state.copyWith(words: words, loading: false);
      unawaited(_refreshSavedWords(words));
      ref.read(authControllerProvider.notifier).refreshProfile();
    } catch (e) {
      state = state.copyWith(loading: false, error: getFunctionErrorMessage(e));
    }
  }

  Future<void> _refreshSavedWords(List<VocabWord> words) async {
    if (words.isEmpty) return;
    try {
      final rows = await supabase
          .from('word_progress')
          .select('word')
          .inFilter('word', words.map((w) => w.word).toList());
      state = state.copyWith(
        savedWords: rows.map((r) => r['word'] as String).toSet(),
      );
    } catch (_) {
      // Không nghiêm trọng: chỉ ảnh hưởng badge "Đã lưu".
    }
  }

  Future<void> saveWord(VocabWord word) async {
    state = state.copyWith(savingWord: word.word);
    try {
      await supabase.functions
          .invoke('create-word-progress', body: word.toCreateProgressBody());
      state = state.copyWith(
        savedWords: {...state.savedWords, word.word},
        savingWord: null,
      );
    } catch (_) {
      state = state.copyWith(savingWord: null);
    }
  }
}

final vocabControllerProvider =
    StateNotifierProvider.autoDispose<VocabController, VocabState>(
  (ref) => VocabController(ref),
);

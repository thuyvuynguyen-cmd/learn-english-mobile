import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/supabase_client.dart';
import '../data/grammar_topics.dart';
import '../models/grammar_question.dart';
import 'auth_provider.dart';

const _unset = Object();

class GrammarState {
  final GrammarQuestion? question;
  final List<GrammarQuestion> queue;
  final bool loading;
  final String? error;

  const GrammarState({
    this.question,
    this.queue = const [],
    this.loading = false,
    this.error,
  });

  GrammarState copyWith({
    Object? question = _unset,
    List<GrammarQuestion>? queue,
    bool? loading,
    Object? error = _unset,
  }) {
    return GrammarState(
      question: identical(question, _unset)
          ? this.question
          : question as GrammarQuestion?,
      queue: queue ?? this.queue,
      loading: loading ?? this.loading,
      error: identical(error, _unset) ? this.error : error as String?,
    );
  }
}

/// Port of `src/hooks/useGrammarPractice.js`.
class GrammarController extends StateNotifier<GrammarState> {
  GrammarController(this.ref) : super(const GrammarState());

  final Ref ref;
  ExerciseTypeId? _lastType;
  String? _lastTopicId;

  bool _checkQuota() {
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
        return false;
      }
    }
    return true;
  }

  Future<List<GrammarQuestion>> _fetchBatch(
      ExerciseTypeId type, String topicId) async {
    final res = await supabase.functions.invoke('generate-grammar-exercise', body: {
      'exerciseType': exerciseTypeToId(type),
      'topicId': topicId,
      'count': grammarBatchSize,
    });
    final data = res.data as Map<String, dynamic>?;
    final list = (data?['exercises'] as List?) ?? [];
    if (list.isEmpty) throw Exception('Không nhận được nội dung từ server.');
    return list
        .map((e) => GrammarQuestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> generateQuestion(ExerciseTypeId type, String topicId) async {
    if (!_checkQuota()) return;

    _lastType = type;
    _lastTopicId = topicId;
    state = state.copyWith(loading: true, error: null, question: null, queue: []);

    try {
      final exercises = await _fetchBatch(type, topicId);
      state = state.copyWith(
        question: exercises.first,
        queue: exercises.sublist(1),
        loading: false,
      );
      ref.read(authControllerProvider.notifier).refreshProfile();
    } catch (e) {
      state = state.copyWith(loading: false, error: getFunctionErrorMessage(e));
    }
  }

  Future<void> nextQuestion() async {
    if (state.queue.isNotEmpty) {
      final next = state.queue.first;
      state = state.copyWith(question: next, queue: state.queue.sublist(1));
      return;
    }

    if (_lastType == null || _lastTopicId == null) return;
    if (!_checkQuota()) return;

    state = state.copyWith(loading: true, error: null, question: null);
    try {
      final exercises = await _fetchBatch(_lastType!, _lastTopicId!);
      state = state.copyWith(
        question: exercises.first,
        queue: exercises.sublist(1),
        loading: false,
      );
      ref.read(authControllerProvider.notifier).refreshProfile();
    } catch (e) {
      state = state.copyWith(loading: false, error: getFunctionErrorMessage(e));
    }
  }

  void reset() {
    _lastType = null;
    _lastTopicId = null;
    state = const GrammarState();
  }
}

final grammarControllerProvider =
    StateNotifierProvider.autoDispose<GrammarController, GrammarState>(
  (ref) => GrammarController(ref),
);

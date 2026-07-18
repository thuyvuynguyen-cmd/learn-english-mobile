import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/supabase_client.dart';
import '../models/writing_result.dart';
import 'auth_provider.dart';

const _unset = Object();

class WritingState {
  final WritingResult? result;
  final bool loading;
  final String? error;

  const WritingState({this.result, this.loading = false, this.error});

  WritingState copyWith({
    Object? result = _unset,
    bool? loading,
    Object? error = _unset,
  }) {
    return WritingState(
      result: identical(result, _unset) ? this.result : result as WritingResult?,
      loading: loading ?? this.loading,
      error: identical(error, _unset) ? this.error : error as String?,
    );
  }
}

/// Port of `src/hooks/useWritingPractice.js`.
class WritingController extends StateNotifier<WritingState> {
  WritingController(this.ref) : super(const WritingState());

  final Ref ref;

  Future<void> analyzeWriting(String userText) async {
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

    state = state.copyWith(loading: true, error: null, result: null);

    try {
      final res = await supabase.functions
          .invoke('analyze-writing', body: {'userText': userText});
      final data = res.data as Map<String, dynamic>?;
      final resultJson = data?['result'];
      if (resultJson == null) throw Exception('Không nhận được nội dung từ server.');

      final result = WritingResult.fromJson(resultJson as Map<String, dynamic>);
      state = state.copyWith(result: result, loading: false);
      ref.read(authControllerProvider.notifier).refreshProfile();
    } catch (e) {
      state = state.copyWith(loading: false, error: getFunctionErrorMessage(e));
    }
  }

  void reset() {
    state = const WritingState();
  }
}

final writingControllerProvider =
    StateNotifierProvider.autoDispose<WritingController, WritingState>(
  (ref) => WritingController(ref),
);

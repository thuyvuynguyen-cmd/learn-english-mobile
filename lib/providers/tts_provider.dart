import 'dart:convert';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/supabase_client.dart';
import 'auth_provider.dart';

const _unset = Object();

class TtsState {
  final String? loadingText;
  final String? limitError;

  const TtsState({this.loadingText, this.limitError});

  TtsState copyWith({
    Object? loadingText = _unset,
    Object? limitError = _unset,
  }) {
    return TtsState(
      loadingText:
          identical(loadingText, _unset) ? this.loadingText : loadingText as String?,
      limitError:
          identical(limitError, _unset) ? this.limitError : limitError as String?,
    );
  }
}

/// Port of `src/hooks/useTextToSpeech.js`, simplified to playback-only
/// (no seek/pause/resume UI is used by the ported screens).
class TtsController extends StateNotifier<TtsState> {
  TtsController(this.ref) : super(const TtsState());

  final Ref ref;
  final AudioPlayer _player = AudioPlayer();
  final Map<String, Uint8List> _cache = {};

  Future<void> speak(String text) async {
    if (state.loadingText == text) return;

    final auth = ref.read(authControllerProvider).value;
    final profile = auth?.profile;
    final limits = auth?.limits;
    if (profile != null && limits != null) {
      final used = profile.ttsUsedCount;
      final max = limits.maxTtsCalls;
      if (max != null && used >= max) {
        state = state.copyWith(
          limitError: 'Bạn đã dùng hết $max lượt nghe TTS. Nâng cấp tài khoản để tiếp tục.',
        );
        return;
      }
    }

    state = state.copyWith(limitError: null);

    final cached = _cache[text];
    if (cached != null) {
      await _player.play(BytesSource(cached));
      return;
    }

    state = state.copyWith(loadingText: text);
    try {
      final res =
          await supabase.functions.invoke('text-to-speech', body: {'text': text});
      final data = res.data as Map<String, dynamic>?;
      final audioContent = data?['audioContent'] as String?;
      if (audioContent == null) throw Exception('Không có dữ liệu âm thanh.');

      final bytes = base64Decode(audioContent);
      _cache[text] = bytes;
      await _player.play(BytesSource(bytes));
      ref.read(authControllerProvider.notifier).refreshProfile();
    } catch (e) {
      final msg = getFunctionErrorMessage(e);
      if (msg == quotaExceededMsg) {
        state = state.copyWith(limitError: msg);
      }
    } finally {
      state = state.copyWith(loadingText: null);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

final ttsControllerProvider =
    StateNotifierProvider.autoDispose<TtsController, TtsState>(
  (ref) => TtsController(ref),
);

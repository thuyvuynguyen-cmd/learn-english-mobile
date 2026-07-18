import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../models/user_profile.dart';

/// Mirrors the shape returned by `useAuth()` in the web app.
class AuthData {
  final Session? session;
  final UserProfile? profile;
  final AccountLimits? limits;

  const AuthData({this.session, this.profile, this.limits});
}

/// Port of `src/hooks/useAuth.js`: tracks the Supabase session and, once
/// signed in, loads the matching `users` row + `account_types` limits.
class AuthController extends StateNotifier<AsyncValue<AuthData>> {
  AuthController() : super(const AsyncValue.loading()) {
    _init();
  }

  StreamSubscription<AuthState>? _sub;

  Future<void> _init() async {
    final initialSession = supabase.auth.currentSession;
    if (initialSession != null) {
      await _loadProfile(initialSession);
    } else {
      state = const AsyncValue.data(AuthData());
    }

    _sub = supabase.auth.onAuthStateChange.listen((event) async {
      final session = event.session;
      if (session != null) {
        await _loadProfile(session);
      } else {
        state = const AsyncValue.data(AuthData());
      }
    });
  }

  Future<void> _loadProfile(Session session) async {
    try {
      final profileRow = await supabase
          .from('users')
          .select('*')
          .eq('id', session.user.id)
          .maybeSingle();

      if (profileRow == null) {
        state = AsyncValue.data(AuthData(session: session));
        return;
      }

      final profile = UserProfile.fromJson(profileRow);

      final limitsRow = await supabase
          .from('account_types')
          .select('name, max_tts_calls, max_generate_calls')
          .eq('name', profile.accountType)
          .maybeSingle();

      state = AsyncValue.data(AuthData(
        session: session,
        profile: profile,
        limits: limitsRow != null ? AccountLimits.fromJson(limitsRow) : null,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refreshProfile() async {
    final session = supabase.auth.currentSession;
    if (session != null) await _loadProfile(session);
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await supabase.auth.signInWithPassword(email: email, password: password);
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  /// Returns null on success, an error message on failure, or the fixed
  /// "check your email" confirmation copy used by the web app on success.
  Future<String?> signUp(String email, String password) async {
    try {
      await supabase.auth.signUp(email: email, password: password);
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<AuthData>>(
  (ref) => AuthController(),
);

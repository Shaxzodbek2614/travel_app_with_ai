import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:loyiha/data/repositories/auth_repository.dart';

/// Provides a singleton instance of [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

/// Streams authentication state changes from Supabase.
/// Widgets can watch this to react to login/logout events.
final authStateProvider = StreamProvider<AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges;
});

/// Manages authentication operations with loading/error/success states.
///
/// Each method follows the same pattern:
/// 1. Set state to [AsyncLoading]
/// 2. Perform the async operation
/// 3. Set state to [AsyncData] on success or [AsyncError] on failure
class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier(this._ref) : super(const AsyncData<void>(null));

  final Ref _ref;

  AuthRepository get _repo => _ref.read(authRepositoryProvider);

  /// Signs in a user with email and password credentials.
  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading<void>();
    try {
      await _repo.signInWithEmail(email, password);
      state = const AsyncData<void>(null);
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow; // Xatolikni UI'ga qayta yuboramiz
    }
  }

  /// Creates a new user account with email, password, and username.
  Future<void> signUp(String email, String password, String username) async {
    state = const AsyncLoading<void>();
    try {
      await _repo.signUpWithEmail(email, password, username);
      state = const AsyncData<void>(null);
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }

  /// Initiates Google OAuth sign-in flow.
  Future<void> signInWithGoogle() async {
    state = const AsyncLoading<void>();
    try {
      await _repo.signInWithGoogle();
      state = const AsyncData<void>(null);
    } catch (e, st) {
      state = AsyncError<void>(e, st);
      rethrow;
    }
  }

  /// Sends a password reset email to the given address.
  Future<void> resetPassword(String email) async {
    state = const AsyncLoading<void>();
    try {
      await _repo.resetPassword(email);
      state = const AsyncData<void>(null);
    } catch (e, st) {
      state = AsyncError<void>(e, st);
    }
  }

  /// Signs the current user out and clears the session.
  Future<void> signOut() async {
    state = const AsyncLoading<void>();
    try {
      await _repo.signOut();
      state = const AsyncData<void>(null);
    } catch (e, st) {
      state = AsyncError<void>(e, st);
    }
  }
}

/// Provides the [AuthNotifier] to the widget tree.
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(ref);
});

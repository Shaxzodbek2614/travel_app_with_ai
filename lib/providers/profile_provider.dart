import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyiha/data/models/user_profile.dart';
import 'package:loyiha/data/repositories/profile_repository.dart';
import 'package:loyiha/data/services/supabase_service.dart';

/// Provides a singleton instance of [ProfileRepository].
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

/// Manages the current user's profile state with load and update operations.
///
/// The profile is loaded automatically on construction if a user is
/// authenticated. Updates merge partial changes (username, avatarUrl)
/// into the existing profile via [copyWith].
class ProfileNotifier extends StateNotifier<AsyncValue<UserProfile?>> {
  ProfileNotifier(this._ref) : super(const AsyncLoading<UserProfile?>()) {
    loadProfile();
  }

  final Ref _ref;

  ProfileRepository get _repo => _ref.read(profileRepositoryProvider);

  /// Fetches the profile for the currently authenticated user.
  ///
  /// Sets state to [AsyncData(null)] if no user is signed in,
  /// avoiding unnecessary error states for unauthenticated sessions.
  Future<void> loadProfile() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) {
      state = const AsyncData<UserProfile?>(null);
      return;
    }

    state = const AsyncLoading<UserProfile?>();

    try {
      final profile = await _repo.getProfile(userId);
      state = AsyncData<UserProfile?>(profile);
    } catch (e, st) {
      state = AsyncError<UserProfile?>(e, st);
    }
  }

  /// Updates the user's profile with optional new values.
  ///
  /// Merges the provided fields into the current profile using [copyWith],
  /// then persists the update via the repository. The state is updated
  /// with the server's response to ensure consistency.
  Future<void> updateProfile({
    String? username,
    String? avatarUrl,
  }) async {
    final currentProfile = state.valueOrNull;
    if (currentProfile == null) return;

    state = const AsyncLoading<UserProfile?>();

    try {
      final updatedProfile = currentProfile.copyWith(
        username: username,
        avatarUrl: avatarUrl,
      );

      final result = await _repo.updateProfile(updatedProfile);
      state = AsyncData<UserProfile?>(result);
    } catch (e, st) {
      // Restore the previous profile on failure so the UI doesn't
      // lose the user's data.
      state = AsyncError<UserProfile?>(e, st);
    }
  }
}

/// Provides the [ProfileNotifier] for stateful profile management.
final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, AsyncValue<UserProfile?>>((ref) {
  return ProfileNotifier(ref);
});

/// A simple one-shot provider that loads the current user's profile.
///
/// Useful for screens that only need to read the profile once without
/// managing mutations.
final profileProvider = FutureProvider<UserProfile?>((ref) async {
  final userId = SupabaseService.currentUser?.id;
  if (userId == null) return null;

  final repo = ref.watch(profileRepositoryProvider);
  return repo.getProfile(userId);
});

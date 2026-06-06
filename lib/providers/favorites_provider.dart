import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyiha/data/models/destination.dart';
import 'package:loyiha/data/repositories/favorites_repository.dart';
import 'package:loyiha/data/services/supabase_service.dart';

/// Provides a singleton instance of [FavoritesRepository].
final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepository();
});

/// Manages the user's favorites list with optimistic UI updates.
///
/// Optimistic updates mean the UI reflects changes immediately before
/// the server confirms them. If the server call fails, the previous
/// state is restored and an error is surfaced.
class FavoritesNotifier extends StateNotifier<AsyncValue<List<Destination>>> {
  FavoritesNotifier(this._ref) : super(const AsyncLoading<List<Destination>>()) {
    loadFavorites();
  }

  final Ref _ref;

  FavoritesRepository get _repo => _ref.read(favoritesRepositoryProvider);

  /// Loads all favorites for the currently authenticated user.
  Future<void> loadFavorites() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) {
      state = const AsyncData<List<Destination>>([]);
      return;
    }

    state = const AsyncLoading<List<Destination>>();

    try {
      final favorites = await _repo.getFavorites(userId);
      state = AsyncData<List<Destination>>(favorites);
    } catch (e, st) {
      state = AsyncError<List<Destination>>(e, st);
    }
  }

  /// Toggles the favorite status for a given destination.
  ///
  /// Uses optimistic updates: the local list is modified immediately,
  /// then the server call is made. On failure, the previous state is
  /// restored so the user sees the revert.
  Future<void> toggleFavorite(String destinationId) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    final previousState = state;
    final currentFavorites = state.valueOrNull ?? [];

    final isFav = currentFavorites.any((d) => d.id == destinationId);

    if (isFav) {
      // Optimistically remove from the list.
      state = AsyncData<List<Destination>>(
        currentFavorites.where((d) => d.id != destinationId).toList(),
      );

      try {
        await _repo.removeFavorite(userId, destinationId);
      } catch (e) {
        // Revert on failure.
        state = previousState;
        rethrow;
      }
    } else {
      // Optimistically add a placeholder — we'll reload the full list
      // from the server after the insert succeeds to get complete data.
      try {
        await _repo.addFavorite(userId, destinationId);
        // Reload to get the full Destination object from the server.
        await loadFavorites();
      } catch (e) {
        // Revert on failure.
        state = previousState;
        rethrow;
      }
    }
  }

  /// Checks whether a specific destination is in the current favorites.
  bool isFavorite(String destinationId) {
    final favorites = state.valueOrNull ?? [];
    return favorites.any((d) => d.id == destinationId);
  }
}

/// Provides the [FavoritesNotifier] to the widget tree.
///
/// Uses [autoDispose] so the favorites list is cleared and the notifier
/// is disposed when no widget is listening — e.g. after sign-out.
final favoritesProvider = StateNotifierProvider.autoDispose<FavoritesNotifier,
    AsyncValue<List<Destination>>>((ref) {
  return FavoritesNotifier(ref);
});

/// A convenient per-destination provider that returns whether the given
/// [destinationId] is currently in the user's favorites.
///
/// Widgets can watch `isFavoriteProvider('some-id')` to get a reactive bool.
final isFavoriteProvider = Provider.family<bool, String>((ref, destinationId) {
  final favoritesAsync = ref.watch(favoritesProvider);
  final favorites = favoritesAsync.valueOrNull ?? [];
  return favorites.any((d) => d.id == destinationId);
});

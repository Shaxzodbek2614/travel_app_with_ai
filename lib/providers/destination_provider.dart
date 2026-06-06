import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loyiha/data/models/destination.dart';
import 'package:loyiha/data/repositories/destination_repository.dart';

/// Provides a singleton instance of [DestinationRepository].
final destinationRepositoryProvider = Provider<DestinationRepository>((ref) {
  return DestinationRepository();
});

/// Immutable state class for the paginated destinations list.
///
/// Uses [copyWith] to produce new state snapshots, ensuring the UI
/// rebuilds only when the state reference changes.
class DestinationsState {
  const DestinationsState({
    this.destinations = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.error,
  });

  final List<Destination> destinations;
  final bool isLoading;
  final bool hasMore;
  final String? error;

  /// Factory for the initial empty state before any data is loaded.
  factory DestinationsState.initial() {
    return const DestinationsState();
  }

  DestinationsState copyWith({
    List<Destination>? destinations,
    bool? isLoading,
    bool? hasMore,
    String? error,
  }) {
    return DestinationsState(
      destinations: destinations ?? this.destinations,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error,
    );
  }
}

/// Manages paginated destination fetching with infinite scroll support.
///
/// Tracks the current page internally and appends new results to the
/// existing list. Sets [hasMore] to false when fewer items than [_limit]
/// are returned, signaling the end of available data.
class DestinationsNotifier extends StateNotifier<DestinationsState> {
  DestinationsNotifier(this._ref) : super(DestinationsState.initial()) {
    // Automatically load the first page when the notifier is created.
    loadMore();
  }

  final Ref _ref;
  int _page = 0;
  final int _limit = 10;

  DestinationRepository get _repo =>
      _ref.read(destinationRepositoryProvider);

  /// Loads the next page of destinations and appends them to the list.
  ///
  /// Guards against concurrent loads and stops fetching when no more
  /// data is available.
  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final newDestinations = await _repo.getDestinations(
        page: _page,
        limit: _limit,
      );

      // If the server returned fewer items than requested, we've
      // reached the end of the dataset.
      final hasMore = newDestinations.length >= _limit;

      state = state.copyWith(
        destinations: [...state.destinations, ...newDestinations],
        isLoading: false,
        hasMore: hasMore,
      );

      _page++;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Clears all loaded data and re-fetches from the first page.
  Future<void> refresh() async {
    _page = 0;
    state = DestinationsState.initial();
    await loadMore();
  }
}

/// Provides the paginated [DestinationsNotifier] to the widget tree.
final destinationsProvider =
    StateNotifierProvider<DestinationsNotifier, DestinationsState>((ref) {
  return DestinationsNotifier(ref);
});

/// Fetches the list of popular / highly-rated destinations.
final popularDestinationsProvider =
    FutureProvider<List<Destination>>((ref) async {
  final repo = ref.watch(destinationRepositoryProvider);
  return repo.getPopularDestinations();
});

/// Fetches a single destination by its ID.
/// Uses [.family] so each unique ID gets its own cached provider instance.
final destinationDetailProvider =
    FutureProvider.family<Destination, String>((ref, id) async {
  final repo = ref.watch(destinationRepositoryProvider);
  return repo.getDestinationById(id);
});

/// Holds the current search query string entered by the user.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Reactively fetches search results whenever [searchQueryProvider] changes.
///
/// Returns an empty list when the query is blank to avoid unnecessary
/// network requests.
final searchResultsProvider =
    FutureProvider<List<Destination>>((ref) async {
  final query = ref.watch(searchQueryProvider);

  if (query.trim().isEmpty) {
    return [];
  }

  final repo = ref.watch(destinationRepositoryProvider);
  return repo.searchDestinations(query);
});

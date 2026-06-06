import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import 'package:loyiha/data/services/local_storage_service.dart';
import 'package:loyiha/providers/destination_provider.dart';
import 'package:loyiha/providers/favorites_provider.dart';
import 'package:loyiha/widgets/destination_card.dart';
import 'package:loyiha/widgets/loading_widget.dart';
import 'package:loyiha/widgets/error_widget.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  List<String> _recentSearches = [];

  @override
  void initState() {
    super.initState();
    _recentSearches = LocalStorageService.getRecentSearches();
    // Sync the text field with the current search query provider state
    final currentQuery = ref.read(searchQueryProvider);
    if (currentQuery.isNotEmpty) {
      _searchController.text = currentQuery;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Debounces the search input by 300ms before updating the provider
  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      ref.read(searchQueryProvider.notifier).state = query.trim();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).state = '';
    setState(() {});
  }

  void _performSearch(String query) {
    _searchController.text = query;
    ref.read(searchQueryProvider.notifier).state = query.trim();
    // Save to recent searches
    LocalStorageService.addRecentSearch(query.trim());
    setState(() {
      _recentSearches = LocalStorageService.getRecentSearches();
    });
  }

  void _clearRecentSearches() {
    LocalStorageService.clearRecentSearches();
    setState(() {
      _recentSearches = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final query = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _searchController,
          autofocus: true,
          onChanged: _onSearchChanged,
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              _performSearch(value);
            }
          },
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Search destinations...',
            hintStyle: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.close_rounded,
                        color: colorScheme.onSurfaceVariant),
                    onPressed: _clearSearch,
                  )
                : null,
          ),
        ),
      ),
      body: query.isEmpty
          ? _buildRecentSearches(theme, colorScheme)
          : _buildSearchResults(searchResults, theme, colorScheme),
    );
  }

  // ── Recent Searches View ──────────────────────────────────────────────────

  Widget _buildRecentSearches(ThemeData theme, ColorScheme colorScheme) {
    if (_recentSearches.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_rounded,
              size: 80,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.25),
            ),
            const SizedBox(height: 16),
            Text(
              'Start searching',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                fontFamily: 'Outfit',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Find your next dream destination',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 500.ms)
          .scale(begin: const Offset(0.95, 0.95), duration: 500.ms);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Outfit',
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              TextButton(
                onPressed: _clearRecentSearches,
                child: Text(
                  'Clear All',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
        ),

        // List of recent searches
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: _recentSearches.length,
            itemBuilder: (context, index) {
              final search = _recentSearches[index];
              return ListTile(
                leading: Icon(Icons.history_rounded,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                    size: 20),
                title: Text(
                  search,
                  style: theme.textTheme.bodyLarge,
                ),
                trailing: Icon(Icons.north_west_rounded,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                    size: 16),
                onTap: () => _performSearch(search),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              )
                  .animate()
                  .fadeIn(duration: 300.ms, delay: (index * 50).ms)
                  .slideX(
                    begin: -0.05,
                    end: 0,
                    duration: 300.ms,
                    delay: (index * 50).ms,
                  );
            },
          ),
        ),
      ],
    );
  }

  // ── Search Results View ───────────────────────────────────────────────────

  Widget _buildSearchResults(
    AsyncValue searchResults,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return searchResults.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: ShimmerList(itemCount: 4),
      ),
      error: (error, _) => Center(
        child: AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(searchResultsProvider),
        ),
      ),
      data: (destinations) {
        if (destinations.isEmpty) {
          return _buildEmptyResults(theme, colorScheme);
        }

        // Save the query to recent searches on first data load
        final query = ref.read(searchQueryProvider);
        if (query.isNotEmpty && !_recentSearches.contains(query)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            LocalStorageService.addRecentSearch(query);
            setState(() {
              _recentSearches = LocalStorageService.getRecentSearches();
            });
          });
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          itemCount: destinations.length,
          itemBuilder: (context, index) {
            final dest = destinations[index];
            final isFav = ref.watch(isFavoriteProvider(dest.id));
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: DestinationCard(
                destination: dest,
                onTap: () => context.push('/destination/${dest.id}'),
                onFavoriteTap: () => ref
                    .read(favoritesProvider.notifier)
                    .toggleFavorite(dest.id),
                isFavorite: isFav,
              ),
            )
                .animate()
                .fadeIn(duration: 350.ms, delay: (index * 60).ms)
                .slideY(
                  begin: 0.06,
                  end: 0,
                  duration: 350.ms,
                  delay: (index * 60).ms,
                );
          },
        );
      },
    );
  }

  Widget _buildEmptyResults(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 80,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.25),
          ),
          const SizedBox(height: 16),
          Text(
            'No results found',
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: 'Outfit',
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching with different keywords',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms)
        .scale(begin: const Offset(0.95, 0.95), duration: 500.ms);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

import 'package:loyiha/data/models/destination.dart';
import 'package:loyiha/providers/destination_provider.dart';
import 'package:loyiha/providers/favorites_provider.dart';
import 'package:loyiha/providers/profile_provider.dart';
import 'package:loyiha/widgets/destination_card.dart';
import 'package:loyiha/widgets/loading_widget.dart';
import 'package:loyiha/widgets/error_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Triggers loadMore when scrolled near the bottom of the list
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      final state = ref.read(destinationsProvider);
      if (!state.isLoading && state.hasMore && state.error == null) {
        ref.read(destinationsProvider.notifier).loadMore();
      }
    }
  }

  Future<void> _onRefresh() async {
    // Refresh both popular and paginated destinations
    ref.invalidate(popularDestinationsProvider);
    await ref.read(destinationsProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final popularAsync = ref.watch(popularDestinationsProvider);
    final destinationsState = ref.watch(destinationsProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Derive greeting username
    final username = profileAsync.whenOrNull(
      data: (profile) => profile?.username,
    );
    final greeting = username != null && username.isNotEmpty
        ? 'Hello, $username!'
        : 'Hello, Traveler!';

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        edgeOffset: kToolbarHeight + MediaQuery.of(context).padding.top,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Sliver App Bar with greeting ──
            SliverAppBar(
              floating: true,
              pinned: false,
              expandedHeight: 120,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsets.only(left: 20, bottom: 16, right: 20),
                title: Text(
                  greeting,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.primary,
                        colorScheme.primary.withValues(alpha: 0.75),
                        colorScheme.tertiary,
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined,
                      color: Colors.white),
                  onPressed: () {
                    // Decorative – no action
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),

            // ── Search Bar ──
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: GestureDetector(
                  onTap: () => context.go('/search'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded,
                            color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 12),
                        Text(
                          'Search destinations...',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 100.ms)
                  .slideY(begin: 0.1, end: 0, duration: 400.ms),
            ),

            // ── Popular Destinations Section ──
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'Popular Destinations',
                onSeeAll: () => context.go('/search'),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 200.ms),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 220,
                child: popularAsync.when(
                  loading: () => _buildShimmerHorizontalList(),
                  error: (error, _) => Center(
                    child: AppErrorWidget(
                      message: error.toString(),
                      onRetry: () =>
                          ref.invalidate(popularDestinationsProvider),
                    ),
                  ),
                  data: (destinations) {
                    if (destinations.isEmpty) {
                      return Center(
                        child: Text(
                          'No popular destinations yet',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: destinations.length,
                      itemBuilder: (context, index) {
                        final dest = destinations[index];
                        return _DestinationCardCompact(
                          destination: dest,
                          onTap: () =>
                              context.push('/destination/${dest.id}'),
                          onFavoriteTap: () => ref
                              .read(favoritesProvider.notifier)
                              .toggleFavorite(dest.id),
                          isFavorite: ref.watch(isFavoriteProvider(dest.id)),
                        )
                            .animate()
                            .fadeIn(
                              duration: 400.ms,
                              delay: (300 + index * 80).ms,
                            )
                            .slideX(
                              begin: 0.15,
                              end: 0,
                              duration: 400.ms,
                              delay: (300 + index * 80).ms,
                            );
                      },
                    );
                  },
                ),
              ),
            ),

            // ── Recommended for You Header ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _SectionHeader(title: 'Recommended for You'),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 400.ms),
            ),

            // ── Recommended Destinations (infinite scroll) ──
            _buildRecommendedList(
              destinationsState,
              theme,
              colorScheme,
            ),

            // ── Bottom Loading Indicator ──
            if (destinationsState.isLoading &&
                destinationsState.destinations.isNotEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),

            // Bottom padding so content isn't hidden behind nav bar
            const SliverToBoxAdapter(
              child: SizedBox(height: 24),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the recommended destinations sliver list with error/loading states
  Widget _buildRecommendedList(
    DestinationsState state,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    // Initial loading state
    if (state.isLoading && state.destinations.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ShimmerList(itemCount: 3),
        ),
      );
    }

    // Error with no data
    if (state.error != null && state.destinations.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: AppErrorWidget(
            message: state.error!,
            onRetry: () => ref.read(destinationsProvider.notifier).refresh(),
          ),
        ),
      );
    }

    // Data list
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final dest = state.destinations[index];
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
                .fadeIn(
                  duration: 400.ms,
                  delay: (500 + index * 60).ms,
                )
                .slideY(
                  begin: 0.08,
                  end: 0,
                  duration: 400.ms,
                  delay: (500 + index * 60).ms,
                );
          },
          childCount: state.destinations.length,
        ),
      ),
    );
  }

  /// Shimmer placeholder for the horizontal popular list
  Widget _buildShimmerHorizontalList() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: ShimmerCard(
            width: 170,
            height: 200,
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Header
// ─────────────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: 'Outfit',
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: Text(
                'See All',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact Destination Card (for horizontal list)
// ─────────────────────────────────────────────────────────────────────────────

class _DestinationCardCompact extends StatelessWidget {
  final Destination destination;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool isFavorite;

  const _DestinationCardCompact({
    required this.destination,
    required this.onTap,
    required this.onFavoriteTap,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 170,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Background image
                CachedNetworkImage(
                  imageUrl: destination.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Icon(Icons.image_not_supported_outlined,
                        color: colorScheme.onSurfaceVariant),
                  ),
                ),

                // Gradient overlay for text readability
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.15),
                        Colors.black.withValues(alpha: 0.65),
                      ],
                      stops: const [0.3, 0.6, 1.0],
                    ),
                  ),
                ),

                // Favorite button
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: onFavoriteTap,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite ? Colors.redAccent : Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),

                // Bottom info
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        destination.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Outfit',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              color: Colors.white70, size: 12),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              '${destination.city}, ${destination.country}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Colors.amber, size: 14),
                          const SizedBox(width: 3),
                          Text(
                            destination.rating.toStringAsFixed(1),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

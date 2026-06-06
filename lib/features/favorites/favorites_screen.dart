import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import 'package:loyiha/data/models/destination.dart';
import 'package:loyiha/providers/favorites_provider.dart';
import 'package:loyiha/widgets/destination_card.dart';
import 'package:loyiha/widgets/loading_widget.dart';
import 'package:loyiha/widgets/error_widget.dart';
import 'package:loyiha/core/utils.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_rounded, color: colorScheme.primary, size: 22),
            const SizedBox(width: 8),
            Text(
              'My Favorites',
              style: theme.textTheme.titleLarge?.copyWith(
                fontFamily: 'Outfit',
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.read(favoritesProvider.notifier).loadFavorites();
        },
        child: favoritesAsync.when(
          loading: () => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ShimmerList(itemCount: 4),
          ),
          error: (error, _) => ListView(
            // Allow pull-to-refresh even on error
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: Center(
                  child: AppErrorWidget(
                    message: error.toString(),
                    onRetry: () =>
                        ref.read(favoritesProvider.notifier).loadFavorites(),
                  ),
                ),
              ),
            ],
          ),
          data: (destinations) {
            if (destinations.isEmpty) {
              return _buildEmptyState(context, theme, colorScheme);
            }
            return _buildFavoritesList(context, ref, destinations, theme, colorScheme);
          },
        ),
      ),
    );
  }

  // ── Empty State ────────────────────────────────────────────────────────────

  Widget _buildEmptyState(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return ListView(
      // Allows pull-to-refresh on empty state
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.favorite_border_rounded,
                    size: 72,
                    color: colorScheme.primary.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'No Favorites Yet',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: Text(
                    'Start exploring and save your dream destinations',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(Icons.explore_rounded),
                  label: const Text('Explore'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .scale(
                  begin: const Offset(0.9, 0.9),
                  end: const Offset(1, 1),
                  duration: 600.ms,
                  curve: Curves.easeOutBack,
                ),
          ),
        ),
      ],
    );
  }

  // ── Favorites List ─────────────────────────────────────────────────────────

  Widget _buildFavoritesList(
    BuildContext context,
    WidgetRef ref,
    List<Destination> destinations,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: destinations.length,
      itemBuilder: (context, index) {
        final dest = destinations[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Dismissible(
            key: ValueKey(dest.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_rounded,
                      color: colorScheme.onErrorContainer, size: 28),
                  const SizedBox(height: 4),
                  Text(
                    'Remove',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            confirmDismiss: (direction) async => true,
            onDismissed: (direction) {
              // Remove from favorites
              ref.read(favoritesProvider.notifier).toggleFavorite(dest.id);

              // Show undo snackbar
              showAppSnackBar(
                context,
                '${dest.name} removed from favorites',
                isError: false,
              );
            },
            child: DestinationCard(
              destination: dest,
              onTap: () => context.push('/destination/${dest.id}'),
              onFavoriteTap: () =>
                  ref.read(favoritesProvider.notifier).toggleFavorite(dest.id),
              isFavorite: true, // Always true since it's in the favorites list
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 400.ms, delay: (index * 60).ms)
            .slideX(
              begin: 0.05,
              end: 0,
              duration: 400.ms,
              delay: (index * 60).ms,
            );
      },
    );
  }
}

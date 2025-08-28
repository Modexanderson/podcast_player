// screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/episode_provider.dart';
import '../widgets/episode_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final Set<int> _playingEpisodes = <int>{};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(episodeNotifierProvider.notifier).loadEpisodes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final episodes = ref.watch(episodesProvider);
    final isLoading = ref.watch(isLoadingProvider);
    final error = ref.watch(errorProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Podcast Player',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(episodeNotifierProvider.notifier).loadEpisodes();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _buildBody(episodes, isLoading, error, theme),
    );
  }

  Widget _buildBody(
    List episodes,
    bool isLoading,
    String? error,
    ThemeData theme,
  ) {
    if (error != null) {
      return _buildErrorState(error, theme);
    }

    if (isLoading && episodes.isEmpty) {
      return _buildLoadingState(theme);
    }

    if (episodes.isEmpty) {
      return _buildEmptyState(theme);
    }

    return _buildEpisodesList(episodes, theme);
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'Loading episodes...',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(episodeNotifierProvider.notifier).clearError();
                ref.read(episodeNotifierProvider.notifier).loadEpisodes();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.podcasts_outlined,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No episodes found',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for new content',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEpisodesList(List episodes, ThemeData theme) {
    final playedCount = episodes.where((e) => e.played).length;

    return Column(
      children: [
        // Statistics header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.podcasts, color: theme.colorScheme.onPrimaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${episodes.length} Episodes',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$playedCount played • ${episodes.length - playedCount} remaining',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer.withOpacity(
                          0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              CircularProgressIndicator(
                value: episodes.isNotEmpty ? playedCount / episodes.length : 0,
                backgroundColor: theme.colorScheme.onPrimaryContainer
                    .withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),

        // Episodes list
        Expanded(
          child: ListView.builder(
            itemCount: episodes.length,
            itemBuilder: (context, index) {
              final episode = episodes[index];
              final isPlayingThisEpisode = _playingEpisodes.contains(
                episode.id,
              );

              return EpisodeCard(
                episode: episode,
                isLoading: isPlayingThisEpisode,
                onPlayToggle: () => _handlePlayToggle(episode.id),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _handlePlayToggle(int episodeId) async {
    setState(() {
      _playingEpisodes.add(episodeId);
    });

    try {
      await ref
          .read(episodeNotifierProvider.notifier)
          .markEpisodePlayed(episodeId);
    } finally {
      if (mounted) {
        setState(() {
          _playingEpisodes.remove(episodeId);
        });
      }
    }
  }
}

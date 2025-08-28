// providers/episode_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/episode.dart';
import '../services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(useMockData: true);
});

class EpisodeState {
  final List<Episode> episodes;
  final bool isLoading;
  final String? error;

  const EpisodeState({
    this.episodes = const [],
    this.isLoading = false,
    this.error,
  });

  EpisodeState copyWith({
    List<Episode>? episodes,
    bool? isLoading,
    String? error,
  }) {
    return EpisodeState(
      episodes: episodes ?? this.episodes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class EpisodeNotifier extends StateNotifier<EpisodeState> {
  final ApiService _apiService;

  EpisodeNotifier(this._apiService) : super(const EpisodeState());

  Future<void> loadEpisodes() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final episodes = await _apiService.getEpisodes();
      state = state.copyWith(episodes: episodes, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markEpisodePlayed(int episodeId) async {
    try {
      final updatedEpisode = await _apiService.markEpisodePlayed(episodeId);

      if (updatedEpisode != null) {
        final updatedEpisodes = state.episodes.map((episode) {
          return episode.id == episodeId ? updatedEpisode : episode;
        }).toList();

        state = state.copyWith(episodes: updatedEpisodes);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final episodeNotifierProvider =
    StateNotifierProvider<EpisodeNotifier, EpisodeState>((ref) {
      final apiService = ref.read(apiServiceProvider);
      return EpisodeNotifier(apiService);
    });

final episodesProvider = Provider<List<Episode>>((ref) {
  return ref.watch(episodeNotifierProvider).episodes;
});

final isLoadingProvider = Provider<bool>((ref) {
  return ref.watch(episodeNotifierProvider).isLoading;
});

final errorProvider = Provider<String?>((ref) {
  return ref.watch(episodeNotifierProvider).error;
});

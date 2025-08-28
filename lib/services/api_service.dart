import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/episode.dart';

class ApiService {
  static const String _baseUrl = 'http://localhost:8000/graphql';
  final bool _useMockData;

  ApiService({bool useMockData = false}) : _useMockData = useMockData;

  // GraphQL query to fetch all episodes
  static const String _getEpisodesQuery = '''
    query GetEpisodes {
      getEpisodes {
        id
        title
        description
        played
      }
    }
  ''';

  static const String _markPlayedMutation = '''
    mutation MarkEpisodePlayed(\$episodeId: Int!) {
      markEpisodePlayed(episodeId: \$episodeId) {
        id
        title
        description
        played
      }
    }
  ''';

  static final List<Episode> _mockEpisodes = [
    const Episode(
      id: 1,
      title: "The Future of AI",
      description:
          "Exploring the latest developments in artificial intelligence and machine learning.",
      played: false,
    ),
    const Episode(
      id: 2,
      title: "Sustainable Tech",
      description: "How technology can help solve climate change challenges.",
      played: false,
    ),
    const Episode(
      id: 3,
      title: "Remote Work Revolution",
      description: "The changing landscape of work and digital collaboration.",
      played: true,
    ),
    const Episode(
      id: 4,
      title: "Quantum Computing Basics",
      description:
          "An introduction to quantum computing for everyday developers.",
      played: false,
    ),
    const Episode(
      id: 5,
      title: "Open Source Philosophy",
      description:
          "Why open source software drives innovation in the tech industry.",
      played: false,
    ),
  ];

  Future<List<Episode>> getEpisodes() async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 5000));
      return List.from(_mockEpisodes);
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'query': _getEpisodesQuery}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['errors'] != null) {
          throw Exception('GraphQL errors: ${data['errors']}');
        }

        final episodesJson = data['data']['getEpisodes'] as List;
        return episodesJson.map((json) => Episode.fromJson(json)).toList();
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to fetch episodes: $e');
    }
  }

  Future<Episode?> markEpisodePlayed(int episodeId) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));

      final index = _mockEpisodes.indexWhere((e) => e.id == episodeId);
      if (index != -1) {
        final updatedEpisode = _mockEpisodes[index].copyWith(played: true);
        _mockEpisodes[index] = updatedEpisode;
        return updatedEpisode;
      }
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'query': _markPlayedMutation,
          'variables': {'episodeId': episodeId},
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['errors'] != null) {
          throw Exception('GraphQL errors: ${data['errors']}');
        }

        final episodeJson = data['data']['markEpisodePlayed'];
        return episodeJson != null ? Episode.fromJson(episodeJson) : null;
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to mark episode as played: $e');
    }
  }
}

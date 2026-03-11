import 'package:graphql_flutter/graphql_flutter.dart';

import '../models/anime_detail.dart';
import '../models/character.dart';

class GraphqlService {
  GraphqlService(this._client);

  final GraphQLClient _client;

  // GraphQL: AniList se usa para pedir un "paquete" de datos detallados en una sola consulta.
  Future<AnimeDetail> fetchAnimeDetailByTitle(String title) async {
    const query = r'''
      query AnimeDetail($search: String) {
        Media(search: $search, type: ANIME) {
          title { romaji english native }
          description(asHtml: false)
          episodes
          coverImage { extraLarge large }
          characters(page: 1, perPage: 12, sort: [RELEVANCE, ROLE]) {
            edges {
              role
              node {
                name { full }
                image { large }
              }
            }
          }
        }
      }
    ''';

    final result = await _client.query(
      QueryOptions(
        document: gql(query),
        variables: {'search': title},
        fetchPolicy: FetchPolicy.networkOnly,
      ),
    );

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    final media = result.data?['Media'] as Map<String, dynamic>?;
    if (media == null) {
      throw Exception('No se encontró información en AniList para "$title".');
    }

    final titleMap = media['title'] as Map<String, dynamic>? ?? const {};
    final resolvedTitle =
        (titleMap['romaji'] as String?) ??
        (titleMap['english'] as String?) ??
        (titleMap['native'] as String?) ??
        title;

    // AniList puede devolver descripción con etiquetas HTML; se limpia para mostrar texto plano.
    final descriptionRaw = (media['description'] as String?) ?? '';
    final description = _stripHtml(descriptionRaw).trim();

    final episodes = (media['episodes'] as num?)?.toInt();

    final coverImage = media['coverImage'] as Map<String, dynamic>? ?? const {};
    final coverUrl =
        (coverImage['extraLarge'] as String?) ??
        (coverImage['large'] as String?) ??
        '';

    final charactersContainer = media['characters'] as Map<String, dynamic>? ?? const {};
    final edges = (charactersContainer['edges'] as List<dynamic>? ?? const []);

    final parsedCharacters = edges
        .whereType<Map<String, dynamic>>()
        .map((edge) {
          final role = (edge['role'] as String?) ?? '';
          final node = edge['node'] as Map<String, dynamic>? ?? const {};
          final name = (node['name'] as Map<String, dynamic>?)?['full'] as String?;
          final imageUrl =
              (node['image'] as Map<String, dynamic>?)?['large'] as String?;

          if (name == null || name.trim().isEmpty || imageUrl == null || imageUrl.isEmpty) {
            return null;
          }

          return (role.toUpperCase() == 'MAIN' || role.isEmpty)
              ? Character(name: name.trim(), imageUrl: imageUrl)
              : null;
        })
        .whereType<Character>()
        .toList(growable: false);

    return AnimeDetail(
      title: resolvedTitle,
      description: description.isNotEmpty ? description : 'Sinopsis no disponible.',
      episodes: episodes,
      coverUrl: coverUrl,
      characters: parsedCharacters,
    );
  }

  String _stripHtml(String value) {
    return value
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }
}

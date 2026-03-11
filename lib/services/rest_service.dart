import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/anime_summary.dart';

class RestService {
  RestService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // REST: Jikan se usa solo para traer un listado ligero (id, título, imagen).
  Future<List<AnimeSummary>> fetchAnimeList({int page = 1, int limit = 25}) async {
    final uri = Uri.parse('https://api.jikan.moe/v4/anime')
        .replace(queryParameters: {'page': '$page', 'limit': '$limit'});

    final response = await _client.get(uri);

    if (response.statusCode == 429) {
      throw Exception('Límite de solicitudes alcanzado. Intenta de nuevo en unos segundos.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Error REST (${response.statusCode}) al cargar el directorio.');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = (decoded['data'] as List<dynamic>? ?? const []);

    // Mapeo intencionalmente mínimo para que el "directorio" sea rápido.
    return data
        .whereType<Map<String, dynamic>>()
        .map(AnimeSummary.fromJikanJson)
        .where((a) => a.imageUrl.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<AnimeSummary>> fetchAnimeDirectory({int total = 50}) async {
    final results = <AnimeSummary>[];
    var page = 1;

    while (results.length < total) {
      final remaining = total - results.length;
      final perRequestLimit = remaining > 25 ? 25 : remaining;

      final pageItems = await fetchAnimeList(page: page, limit: perRequestLimit);
      if (pageItems.isEmpty) {
        break;
      }

      results.addAll(pageItems);
      page++;
    }

    if (results.length > total) {
      return results.sublist(0, total);
    }

    return results;
  }
}

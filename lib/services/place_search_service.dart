import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/place_result.dart';
import '../core/utils/app_error.dart';

/// Búsquedas explícitas con Photon/OSM; sin consultas por cada tecla.
class PlaceSearchService {
  PlaceSearchService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  final _cache = <String, List<PlaceResult>>{};
  Future<void> _tail = Future.value();
  DateTime? _lastRequest;
  Future<List<PlaceResult>> search(String text) async {
    final query = text.trim();
    if (query.length < 3 || query.length > 180) {
      throw const AppException(
        'Escribe entre 3 y 180 caracteres: lugar, ciudad o país.',
      );
    }
    final key = query.toLowerCase();
    if (_cache.containsKey(key)) return _cache[key]!;
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    await previous;
    try {
      if (_cache.containsKey(key)) return _cache[key]!;
      if (_lastRequest != null) {
        final wait =
            const Duration(seconds: 1) -
            DateTime.now().difference(_lastRequest!);
        if (wait > Duration.zero) await Future<void>.delayed(wait);
      }
      final endpoint = Uri.parse(
        const String.fromEnvironment(
          'PLACE_SEARCH_URL',
          defaultValue: 'https://photon.komoot.io/api/',
        ),
      );
      if (endpoint.scheme != 'https' || endpoint.host.isEmpty) {
        throw const AppException(
          'El buscador no tiene una dirección HTTPS válida.',
        );
      }
      _lastRequest = DateTime.now();
      final response = await _client
          .get(
            endpoint.replace(queryParameters: {'q': query, 'limit': '5'}),
            headers: {
              'User-Agent':
                  'SideQuest/1.1 (https://github.com/alanherbas/sidequest)',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw const AppException(
          'El buscador no está disponible. Reintenta en un momento.',
        );
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final results = <PlaceResult>[];
      for (final item in data['features'] as List? ?? []) {
        if (item is Map<String, dynamic>) {
          final place = PlaceResult.fromPhoton(item);
          if (place != null) results.add(place);
        }
      }
      if (_cache.length >= 50) _cache.remove(_cache.keys.first);
      return _cache[key] = results;
    } finally {
      done.complete();
    }
  }

  void dispose() => _client.close();
}

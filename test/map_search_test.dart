import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:sidequest/models/place_result.dart';
import 'package:sidequest/services/location_service.dart';
import 'package:sidequest/services/place_search_service.dart';
import 'package:sidequest/viewmodels/map_viewmodel.dart';

class DelayedLocation extends LocationService {
  final result = Completer<LatLng>();
  @override
  Future<LatLng> current() => result.future;
}

void main() {
  test(
    'Photon interpreta coordenadas lon/lat y rechaza resultados inválidos',
    () {
      final result = PlaceResult.fromPhoton({
        'geometry': {
          'coordinates': [-66.15, -17.38],
        },
        'properties': {
          'name': 'Cristo',
          'city': 'Cochabamba',
          'country': 'Bolivia',
        },
      })!;
      expect(result.point.latitude, -17.38);
      expect(result.name, 'Cristo, Cochabamba, Bolivia');
      expect(
        PlaceResult.fromPhoton({
          'geometry': {
            'coordinates': [0, 200],
          },
          'properties': {'name': 'inválido'},
        }),
        null,
      );
    },
  );
  test(
    'búsqueda explícita valida, identifica la app y reutiliza resultados',
    () async {
      var calls = 0;
      final service = PlaceSearchService(
        client: MockClient((request) async {
          calls++;
          expect(request.url.queryParameters['q'], 'Cochabamba, Bolivia');
          expect(request.headers['user-agent'], contains('SideQuest'));
          return http.Response(
            '{"features":[{"geometry":{"coordinates":[-66.15,-17.38]},"properties":{"name":"Cochabamba","country":"Bolivia"}}]}',
            200,
          );
        }),
      );
      await expectLater(service.search('  '), throwsException);
      expect(calls, 0);
      expect(await service.search('Cochabamba, Bolivia'), hasLength(1));
      expect(await service.search('Cochabamba, Bolivia'), hasLength(1));
      expect(calls, 1);
      service.dispose();
    },
  );
  test(
    'una ubicación tardía no desplaza la búsqueda que eligió el usuario',
    () async {
      final location = DelayedLocation();
      final search = PlaceSearchService();
      final vm = MapViewModel(location, search);
      final pending = vm.locate();
      vm.select(const PlaceResult('Lugar elegido', LatLng(-17.38, -66.15)));
      location.result.complete(const LatLng(40, -3));
      await pending;
      expect(vm.focus!.latitude, -17.38);
      expect(vm.currentPoint!.latitude, 40);
      vm.dispose();
      search.dispose();
    },
  );
}

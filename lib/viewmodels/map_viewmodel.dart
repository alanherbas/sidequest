import 'package:latlong2/latlong.dart';

import '../models/place_result.dart';
import '../services/location_service.dart';
import '../services/place_search_service.dart';
import '../core/utils/app_error.dart';
import 'base_viewmodel.dart';

class MapViewModel extends BaseViewModel {
  MapViewModel(this.location, this.searchService);
  final LocationService location;
  final PlaceSearchService searchService;
  bool locating = false, searching = false, _closed = false;
  String? locationError, searchError;
  LatLng? currentPoint, focus;
  int focusRevision = 0, _interaction = 0, _searchVersion = 0;
  List<PlaceResult> results = const [];
  void interacted() => ++_interaction;

  Future<void> locate() async {
    if (locating) return;
    final request = ++_interaction;
    locating = true;
    locationError = null;
    notifyListeners();
    try {
      final point = await location.current();
      if (_closed) return;
      currentPoint = point;
      if (request == _interaction) {
        focus = point;
        ++focusRevision;
      }
    } catch (e) {
      if (!_closed) locationError = friendlyError(e);
    } finally {
      if (!_closed) {
        locating = false;
        notifyListeners();
      }
    }
  }

  Future<void> search(String query) async {
    if (searching) return;
    final version = ++_searchVersion;
    searching = true;
    searchError = null;
    results = const [];
    notifyListeners();
    try {
      final found = await searchService.search(query);
      if (_closed || version != _searchVersion) return;
      results = found;
      if (found.isEmpty) {
        searchError = 'No encontramos lugares. Añade la ciudad o el país.';
      }
    } catch (e) {
      if (!_closed && version == _searchVersion) searchError = friendlyError(e);
    } finally {
      if (!_closed && version == _searchVersion) {
        searching = false;
        notifyListeners();
      }
    }
  }

  void select(PlaceResult result) {
    ++_interaction;
    focus = result.point;
    ++focusRevision;
    results = const [];
    searchError = null;
    notifyListeners();
  }

  void clearSearch() {
    ++_searchVersion;
    results = const [];
    searchError = null;
    searching = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}

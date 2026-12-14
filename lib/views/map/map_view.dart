import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/app_error.dart';
import '../../models/quest.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../viewmodels/quest_viewmodel.dart';
import '../../viewmodels/map_viewmodel.dart';
import '../../services/location_service.dart';
import '../../services/place_search_service.dart';
import '../../widgets/game_widgets.dart';

class MapView extends StatefulWidget {
  const MapView({
    super.key,
    this.questId,
    this.selectLocation = false,
    this.initialLocation,
  });
  final String? questId;
  final bool selectLocation;
  final LatLng? initialLocation;
  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final _map = MapController();
  final _search = TextEditingController();
  late final MapViewModel _vm;
  bool _ready = false;
  int _focusRevision = 0;
  late Future<Quest?> _target;
  LatLng? _chosen;
  Quest? _selected;
  bool _tileError = false;
  int _tileKey = 0;
  @override
  void initState() {
    super.initState();
    _vm = MapViewModel(
      context.read<LocationService>(),
      context.read<PlaceSearchService>(),
    );
    _vm.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.questId == null && widget.initialLocation == null) {
        _vm.locate();
      }
    });
    _chosen = widget.initialLocation;
    final id = widget.questId;
    final local = id == null
        ? null
        : context.read<ProgressViewModel>().localQuest(id);
    _target = id == null || local != null
        ? Future.value(local)
        : context.read<QuestViewModel>().find(id);
  }

  void _changed() {
    if (!mounted) return;
    if (_ready && _vm.focus != null && _focusRevision != _vm.focusRevision) {
      _focusRevision = _vm.focusRevision;
      _map.move(_vm.focus!, 15);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _vm.removeListener(_changed);
    _vm.dispose();
    _search.dispose();
    _map.dispose();
    super.dispose();
  }

  void _tileFailed() {
    if (_tileError) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_tileError) setState(() => _tileError = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final board = context.watch<QuestViewModel>();
    return FutureBuilder<Quest?>(
      future: _target,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('MAPA')),
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: MessagePanel(
                title: 'No pudimos ubicar la misión',
                message: friendlyError(snapshot.error!),
                onRetry: () => setState(() {
                  _target = context.read<QuestViewModel>().find(
                    widget.questId!,
                  );
                }),
              ),
            ),
          );
        }
        final target = snapshot.data;
        final items = [...board.quests];
        if (target != null) {
          // La misión abierta desde detalle se dibuja al final, encima de otros
          // marcadores que compartan las mismas coordenadas.
          items.removeWhere((q) => q.id == target.id);
          items.add(target);
        }
        final center =
            _chosen ??
            (target != null
                ? LatLng(target.latitude, target.longitude)
                : const LatLng(0, 0));
        final content = Stack(
          children: [
            FlutterMap(
              mapController: _map,
              key: ValueKey(widget.questId ?? 'world'),
              options: MapOptions(
                initialCenter: center,
                initialZoom: target != null || _chosen != null ? 15 : 2,
                onMapReady: () {
                  _ready = true;
                  if (_vm.focus != null) {
                    _focusRevision = _vm.focusRevision;
                    _map.move(_vm.focus!, 15);
                  }
                },
                onPositionChanged: (_, hasGesture) {
                  if (hasGesture) _vm.interacted();
                },
                minZoom: 2,
                maxZoom: 19,
                onTap: (position, point) {
                  _vm.interacted();
                  if (widget.selectLocation) {
                    setState(() => _chosen = point);
                  } else {
                    setState(() => _selected = null);
                  }
                },
              ),
              children: [
                TileLayer(
                  key: ValueKey(_tileKey),
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.alanherbas.sidequest',
                  errorTileCallback: (tile, error, stack) => _tileFailed(),
                ),
                MarkerLayer(
                  markers: [
                    if (_vm.currentPoint != null)
                      Marker(
                        point: _vm.currentPoint!,
                        width: 30,
                        height: 30,
                        child: const Tooltip(
                          message: 'Tu ubicación',
                          child: Icon(
                            Icons.my_location,
                            color: Colors.blue,
                            size: 26,
                          ),
                        ),
                      ),
                    if (!widget.selectLocation)
                      ...items.map(
                        (q) => Marker(
                          point: LatLng(q.latitude, q.longitude),
                          width: 52,
                          height: 52,
                          child: IconButton(
                            tooltip: q.title,
                            style: IconButton.styleFrom(
                              backgroundColor: GameColors.dark,
                              foregroundColor: GameColors.lime,
                            ),
                            onPressed: () => setState(() => _selected = q),
                            icon: Icon(categoryIcon(q.category)),
                          ),
                        ),
                      ),
                    if (_chosen != null && widget.selectLocation)
                      Marker(
                        point: _chosen!,
                        width: 52,
                        height: 52,
                        child: const Icon(
                          Icons.location_pin,
                          color: GameColors.dark,
                          size: 52,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Column(
                children: [
                  Material(
                    color: GameColors.dark,
                    borderRadius: BorderRadius.circular(12),
                    child: TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Lugar, ciudad o país',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_vm.searching)
                              const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            else
                              IconButton(
                                tooltip: 'Buscar lugar',
                                icon: const Icon(Icons.arrow_forward),
                                onPressed: () {
                                  FocusScope.of(context).unfocus();
                                  _vm.search(_search.text);
                                },
                              ),
                            IconButton(
                              tooltip: 'Limpiar búsqueda',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _search.clear();
                                _vm.clearSearch();
                              },
                            ),
                          ],
                        ),
                      ),
                      onSubmitted: (value) {
                        FocusScope.of(context).unfocus();
                        _vm.search(value);
                      },
                    ),
                  ),
                  if (_vm.results.isNotEmpty)
                    Material(
                      color: GameColors.dark,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 210),
                        child: ListView(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          children: _vm.results
                              .map(
                                (place) => ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.place_outlined),
                                  title: Text(
                                    place.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onTap: () {
                                    FocusScope.of(context).unfocus();
                                    setState(() {
                                      _selected = null;
                                      if (widget.selectLocation) {
                                        _chosen = place.point;
                                      }
                                    });
                                    _vm.select(place);
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  if (_vm.searchError != null) _mapNotice(_vm.searchError!),
                  if (_vm.locationError != null)
                    Material(
                      color: GameColors.dark,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _vm.locationError!,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Configurar ubicación',
                              onPressed: () => _vm.location.openSettings(),
                              icon: const Icon(Icons.settings_outlined),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (widget.selectLocation)
                    _mapNotice('Toca el mapa para elegir la ubicación.'),
                  if (!widget.selectLocation && board.loading)
                    const LinearProgressIndicator(),
                  if (!widget.selectLocation && items.isEmpty && !board.loading)
                    _mapNotice(
                      board.error ??
                          'Todavía no hay misiones. Puedes explorar el mapa.',
                    ),
                  if (_tileError)
                    _mapNotice(
                      'Algunas partes del mapa no cargaron.',
                      retry: true,
                    ),
                ],
              ),
            ),
            if (_selected != null && !widget.selectLocation)
              Positioned(
                left: 16,
                right: 16,
                bottom: 56,
                child: Material(
                  color: GameColors.dark,
                  borderRadius: BorderRadius.circular(14),
                  child: ListTile(
                    leading: Icon(
                      categoryIcon(_selected!.category),
                      color: GameColors.lime,
                    ),
                    title: Text(_selected!.title),
                    subtitle: Text(_selected!.category.label),
                    trailing: const Icon(Icons.arrow_forward),
                    onTap: () => context.push('/quest/${_selected!.id}'),
                  ),
                ),
              ),
            if (widget.selectLocation)
              Positioned(
                left: 16,
                right: 16,
                bottom: 56,
                child: GameButton(
                  label: _chosen == null
                      ? 'ELIGE UN PUNTO EN EL MAPA'
                      : 'USAR ESTA UBICACIÓN',
                  icon: Icons.check,
                  onPressed: _chosen == null
                      ? null
                      : () => context.pop(_chosen),
                ),
              ),
            Positioned(
              right: 16,
              bottom: 145,
              child: Material(
                color: GameColors.lime,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Mi ubicación',
                  onPressed: _vm.locating ? null : _vm.locate,
                  icon: _vm.locating
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location, color: GameColors.dark),
                ),
              ),
            ),
            Positioned(
              bottom: 4,
              right: 4,
              child: Material(
                color: GameColors.cream,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: GameColors.dark,
                    minimumSize: const Size(48, 44),
                  ),
                  onPressed: () => launchUrl(
                    Uri.parse('https://www.openstreetmap.org/copyright'),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: const Text(
                    '© OpenStreetMap contributors',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
          ],
        );
        return widget.selectLocation || widget.questId != null
            ? Scaffold(
                appBar: AppBar(
                  title: Text(
                    widget.selectLocation
                        ? 'ELIGE TU DESTINO'
                        : target?.title ?? 'MAPA',
                  ),
                ),
                body: content,
              )
            : content;
      },
    );
  }

  Widget _mapNotice(String text, {bool retry = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Material(
      color: GameColors.dark,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Expanded(child: Text(text)),
            if (retry)
              IconButton(
                tooltip: 'Reintentar mapa',
                onPressed: () => setState(() {
                  _tileError = false;
                  _tileKey++;
                }),
                icon: const Icon(Icons.refresh),
              ),
          ],
        ),
      ),
    ),
  );
}

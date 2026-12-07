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
  late Future<Quest?> _target;
  LatLng? _chosen;
  Quest? _selected;
  bool _tileError = false;
  int _tileKey = 0;
  @override
  void initState() {
    super.initState();
    _chosen = widget.initialLocation;
    final id = widget.questId;
    final local = id == null
        ? null
        : context.read<ProgressViewModel>().localQuest(id);
    _target = id == null || local != null
        ? Future.value(local)
        : context.read<QuestViewModel>().find(id);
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
                : items.isNotEmpty
                ? LatLng(items.first.latitude, items.first.longitude)
                : const LatLng(-16.4897, -68.1193));
        final content = Stack(
          children: [
            FlutterMap(
              key: ValueKey(widget.questId ?? 'world'),
              options: MapOptions(
                initialCenter: center,
                initialZoom: target != null || widget.selectLocation ? 15 : 13,
                minZoom: 2,
                maxZoom: 19,
                onTap: (position, point) {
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

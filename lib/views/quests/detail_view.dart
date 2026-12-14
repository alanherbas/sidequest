import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/app_error.dart';
import '../../models/quest.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../viewmodels/quest_viewmodel.dart';
import '../../widgets/game_widgets.dart';

class DetailView extends StatefulWidget {
  const DetailView({super.key, required this.questId});
  final String questId;
  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  late Future<Quest?> _quest;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final local = context.read<ProgressViewModel>().localQuest(widget.questId);
    final current = context.read<QuestViewModel>().byId(widget.questId);
    _quest = current != null
        ? Future.value(current)
        : local != null
        ? Future.value(local)
        : context.read<QuestViewModel>().find(widget.questId);
  }

  Future<void> _act(Quest quest) async {
    final progress = context.read<ProgressViewModel>();
    final completing = progress.status(quest.id) == QuestStatus.active;
    final success = completing
        ? await context.push<bool>('/complete/${quest.id}') == true
        : await progress.act(quest);
    if (!mounted || !success) return;
    if (completing) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(
            Icons.verified_outlined,
            color: GameColors.lime,
            size: 50,
          ),
          title: const Text(
            '¡MISIÓN\nCOMPLETADA!',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Un nuevo recuerdo en tu historia. Tu progreso ya está guardado en este dispositivo.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('SEGUIR EXPLORANDO'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Misión aceptada. La encontrarás en Misiones.'),
        ),
      );
    }
  }

  Future<void> _cancel(Quest quest) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('¿Cancelar misión?'),
        content: const Text(
          'Volverá a estar disponible. No se borrará la publicación.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('VOLVER'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('CANCELAR MISIÓN'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final success = await context.read<ProgressViewModel>().cancel(quest);
    if (mounted && success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Misión cancelada. Puedes aceptarla de nuevo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('PANEL DE MISIÓN')),
      body: FutureBuilder<Quest?>(
        future: _quest,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: MessagePanel(
                title: 'No pudimos abrir la misión',
                message: friendlyError(snapshot.error!),
                onRetry: () => setState(_load),
              ),
            );
          }
          final quest = snapshot.data;
          if (quest == null) {
            return const Center(child: Text('Esta misión no está disponible.'));
          }
          final status = progress.status(quest.id);
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              QuestImage(url: quest.imageUrl, height: 260),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: QuestStatusBadge(status: status),
                    ),
                    const SizedBox(height: 16),
                    SectionHeader(
                      eyebrow: quest.category.label,
                      title: quest.title,
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'TU OBJETIVO',
                      style: TextStyle(
                        color: GameColors.lime,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      quest.description,
                      style: const TextStyle(height: 1.6, fontSize: 16),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Misión de ${quest.creatorName}',
                      style: const TextStyle(color: Color(0xFFB6C9BC)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${quest.latitude.toStringAsFixed(5)}, ${quest.longitude.toStringAsFixed(5)}',
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/map?quest=${quest.id}'),
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('VER UBICACIÓN'),
                    ),
                    ErrorNotice(progress.error),
                    if (status == QuestStatus.active)
                      OutlinedButton.icon(
                        onPressed: progress.busy ? null : () => _cancel(quest),
                        icon: const Icon(Icons.close),
                        label: const Text('CANCELAR MISIÓN'),
                      ),
                    if (status == QuestStatus.completed)
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.push('/experience/${quest.id}'),
                        icon: const Icon(Icons.auto_stories_outlined),
                        label: const Text('MI EXPERIENCIA'),
                      ),
                    const SizedBox(height: 12),
                    if (status != QuestStatus.completed)
                      GameButton(
                        label: status == QuestStatus.active
                            ? 'COMPLETAR MISIÓN'
                            : 'ACEPTAR MISIÓN',
                        icon: status == QuestStatus.active
                            ? Icons.check_circle_outline
                            : Icons.flag_outlined,
                        busy: progress.busy || progress.loading,
                        onPressed: () => _act(quest),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Esta misión ya forma parte de tu historia.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: GameColors.lime),
                        ),
                      ),
                    const SizedBox(height: 12),
                    const Text(
                      'La finalización es manual. Explora con cuidado y respeta cada lugar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Color(0xFFB6C9BC)),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

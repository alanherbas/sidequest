import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/quest.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/quest_viewmodel.dart';
import '../../widgets/game_widgets.dart';
import '../../widgets/quest_card.dart';

class QuestLogView extends StatefulWidget {
  const QuestLogView({super.key});
  @override
  State<QuestLogView> createState() => _QuestLogViewState();
}

class _QuestLogViewState extends State<QuestLogView> {
  QuestStatus _filter = QuestStatus.active;
  bool _own = false;
  Future<void> _delete(Quest quest) async {
    final board = context.read<QuestViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Borrar publicación?'),
        content: const Text(
          'Se quitará de Explorar y del mapa. El historial de progreso ya guardado se conserva.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmed == true) await board.deleteQuest(quest);
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressViewModel>();
    final board = context.watch<QuestViewModel>();
    final uid = context.watch<AuthViewModel>().user?.uid;
    final own = board.quests.where((q) => q.createdBy == uid).toList();
    final items = progress.entries.where((e) => e.status == _filter).toList();
    return RefreshIndicator(
      onRefresh: progress.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SectionHeader(title: 'Misiones'),
          const SizedBox(height: 22),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Mi progreso'),
                selected: !_own,
                onSelected: (_) => setState(() => _own = false),
              ),
              ChoiceChip(
                label: Text('Mis publicaciones (${own.length})'),
                selected: _own,
                onSelected: (_) => setState(() => _own = true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!_own) ...[
            SegmentedButton<QuestStatus>(
              segments: [
                ButtonSegment(
                  value: QuestStatus.active,
                  icon: const Icon(Icons.flag_outlined),
                  label: Text('Activas (${progress.activeCount})'),
                ),
                ButtonSegment(
                  value: QuestStatus.completed,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text('Hechas (${progress.completedCount})'),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (v) => setState(() => _filter = v.first),
            ),
          ],
          const SizedBox(height: 22),
          if (_own) ...[
            ErrorNotice(board.mutationError),
            if (board.loading)
              const Center(child: CircularProgressIndicator())
            else if (board.error != null)
              MessagePanel(
                title: 'No pudimos cargar tus publicaciones',
                message: board.error!,
                onRetry: board.retry,
              )
            else if (own.isEmpty)
              const MessagePanel(
                title: 'Todavía no publicaste misiones',
                message: 'Comparte una experiencia desde Crear.',
              )
            else
              ...own.map(
                (q) => Column(
                  children: [
                    QuestCard(
                      quest: q,
                      status: progress.status(q.id),
                      onTap: () => context.push('/quest/${q.id}'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: board.deletingId != null
                                  ? null
                                  : () async {
                                      await context.push('/edit/${q.id}');
                                    },
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Editar'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: board.deletingId != null
                                  ? null
                                  : () => _delete(q),
                              icon: const Icon(Icons.delete_outline),
                              label: Text(
                                board.deletingId == q.id
                                    ? 'Borrando…'
                                    : 'Borrar',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ] else ...[
            if (progress.loading)
              const Center(child: CircularProgressIndicator())
            else if (progress.error != null)
              MessagePanel(
                title: 'No pudimos abrir tu registro',
                message: progress.error!,
                onRetry: progress.refresh,
              )
            else if (items.isEmpty)
              const MessagePanel(
                title: 'No hay misiones en esta lista',
                message: 'Las misiones que aceptes aparecerán aquí.',
              )
            else
              ...items.map(
                (e) => Column(
                  children: [
                    QuestCard(
                      quest: e.quest,
                      status: e.status,
                      footer: e.completedAt == null
                          ? 'Aceptada · ${_date(e.acceptedAt)}'
                          : 'Completada · ${_date(e.completedAt!)}',
                      onTap: () => context.push('/quest/${e.quest.id}'),
                    ),
                    if (e.status == QuestStatus.completed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              context.push('/experience/${e.quest.id}'),
                          icon: const Icon(Icons.auto_stories_outlined),
                          label: const Text('MI EXPERIENCIA'),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  String _date(DateTime date) {
    final d = date.toLocal();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}

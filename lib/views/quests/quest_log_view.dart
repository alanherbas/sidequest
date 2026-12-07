import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/quest.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../widgets/game_widgets.dart';
import '../../widgets/quest_card.dart';

class QuestLogView extends StatefulWidget {
  const QuestLogView({super.key});
  @override
  State<QuestLogView> createState() => _QuestLogViewState();
}

class _QuestLogViewState extends State<QuestLogView> {
  QuestStatus _filter = QuestStatus.active;
  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressViewModel>();
    final items = progress.entries.where((e) => e.status == _filter).toList();
    return RefreshIndicator(
      onRefresh: progress.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const SectionHeader(
            eyebrow: 'Quest Log · Tu historia',
            title: 'CADA MISIÓN\nCUENTA.',
            subtitle: 'Tu progreso se guarda en este dispositivo, separado por cuenta.',
          ),
          const SizedBox(height: 22),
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
          const SizedBox(height: 22),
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
              title: 'Un capítulo por escribir',
              message: 'Explora el tablero y acepta tu próxima misión.',
            )
          else
            ...items.map(
              (e) => QuestCard(
                quest: e.quest,
                status: e.status,
                footer: e.completedAt == null
                    ? 'Aceptada · ${_date(e.acceptedAt)}'
                    : 'Completada · ${_date(e.completedAt!)}',
                onTap: () => context.push('/quest/${e.quest.id}'),
              ),
            ),
        ],
      ),
    );
  }

  String _date(DateTime date) {
    final d = date.toLocal();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}

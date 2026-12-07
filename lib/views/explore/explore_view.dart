import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../viewmodels/quest_viewmodel.dart';
import '../../widgets/game_widgets.dart';
import '../../widgets/quest_card.dart';

class ExploreView extends StatelessWidget {
  const ExploreView({super.key});
  @override
  Widget build(BuildContext context) {
    final board = context.watch<QuestViewModel>();
    final progress = context.watch<ProgressViewModel>();
    final name = context.select<AuthViewModel, String>(
      (a) => a.user?.username ?? 'Explorador',
    );
    return RefreshIndicator(
      onRefresh: () async {
        board.retry();
        await progress.refresh();
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SectionHeader(
            eyebrow: 'Quest Board · Hola, $name',
            title: 'SAL DE\nLA RUTINA.',
            subtitle: 'Encuentra una misión. Hazla parte de tu historia.',
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: GameColors.lime,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt, color: GameColors.dark, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${progress.completedCount} completadas · ${progress.activeCount} en curso',
                    style: const TextStyle(
                      color: GameColors.dark,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const Icon(Icons.north_east, color: GameColors.dark),
              ],
            ),
          ),
          ErrorNotice(
            context.select<AuthViewModel, String?>((a) => a.profileError),
          ),
          const SizedBox(height: 24),
          Text(
            'MISIONES PARA DESCUBRIR',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          if (board.loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (board.error != null)
            MessagePanel(
              title: 'El tablero necesita un reintento',
              message: board.error!,
              onRetry: board.retry,
            )
          else if (board.quests.isEmpty)
            MessagePanel(
              title: 'El mundo está por explorar',
              message: 'Todavía no hay misiones publicadas. Crea la primera experiencia para otros exploradores.',
              icon: Icons.flag_outlined,
              onRetry: board.retry,
            )
          else
            ...board.quests.map(
              (q) => QuestCard(
                quest: q,
                status: progress.status(q.id),
                onTap: () => context.push('/quest/${q.id}'),
              ),
            ),
          if (!board.loading && board.quests.isEmpty)
            GameButton(
              label: 'CREAR UNA MISIÓN',
              icon: Icons.add,
              onPressed: () => context.go('/create'),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

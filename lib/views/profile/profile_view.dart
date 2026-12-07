import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../widgets/game_widgets.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>(),
        progress = context.watch<ProgressViewModel>();
    final user = auth.user;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(
          eyebrow: 'Ficha del explorador',
          title: 'TÚ ERES\nPROTAGONISTA.',
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: GameColors.panel,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.explore, size: 50, color: GameColors.lime),
              const SizedBox(height: 16),
              Text(
                user?.username ?? 'Explorador',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(user?.email ?? ''),
              const SizedBox(height: 24),
              Text(
                '${progress.completedCount} MISIONES COMPLETADAS',
                style: const TextStyle(
                  color: GameColors.lime,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text('${progress.activeCount} aventuras en curso'),
            ],
          ),
        ),
        ErrorNotice(auth.profileError),
        if (auth.profileError != null)
          OutlinedButton(
            onPressed: auth.profileBusy ? null : auth.retryProfile,
            child: const Text('REINTENTAR PERFIL'),
          ),
        ErrorNotice(progress.error),
        const SizedBox(height: 18),
        const Text(
          'Tus misiones publicadas se comparten en la nube. Tu progreso personal permanece en este dispositivo.',
          style: TextStyle(height: 1.5),
        ),
        const SizedBox(height: 24),
        ErrorNotice(auth.error),
        OutlinedButton.icon(
          onPressed: auth.busy
              ? null
              : () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('¿Cerrar sesión?'),
                      content: const Text(
                        'Tu progreso local se conserva para cuando regreses con esta cuenta.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('VOLVER'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('CERRAR SESIÓN'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) await auth.logout();
                },
          icon: const Icon(Icons.logout),
          label: const Text('CERRAR SESIÓN'),
        ),
      ],
    );
  }
}

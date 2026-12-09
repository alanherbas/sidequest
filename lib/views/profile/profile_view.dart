import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../widgets/game_widgets.dart';
import 'edit_profile_dialog.dart';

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
        const SectionHeader(title: 'Tu perfil'),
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
              const CircleAvatar(
                radius: 24,
                backgroundColor: GameColors.dark,
                child: Icon(Icons.person_outline, color: GameColors.lime),
              ),
              const SizedBox(height: 16),
              Text(
                user?.username ?? 'Explorador',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(user?.email ?? ''),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _ProfileStat(
                      '${progress.completedCount}',
                      'Completadas',
                    ),
                  ),
                  Expanded(
                    child: _ProfileStat('${progress.activeCount}', 'En curso'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: auth.savingProfile || auth.busy
              ? null
              : () async {
                  auth.clearProfileSaveError();
                  final saved = await showDialog<bool>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const EditProfileDialog(),
                  );
                  if (saved == true && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          auth.pendingEmail == null
                              ? 'Perfil guardado.'
                              : 'Revisa el enlace enviado al nuevo correo.',
                        ),
                      ),
                    );
                  }
                },
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Editar cuenta'),
        ),
        if (auth.pendingEmail != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Confirma el enlace enviado a ${auth.pendingEmail}. Tu correo actual se mantiene hasta verificar el nuevo.',
            ),
          ),
        TextButton.icon(
          onPressed: auth.profileBusy || auth.savingProfile
              ? null
              : auth.refreshAccount,
          icon: auth.profileBusy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh, size: 18),
          label: Text(
            auth.pendingEmail == null
                ? 'Actualizar datos'
                : 'Ya verifiqué mi correo',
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
          'Tu progreso se conserva en este dispositivo.',
          style: TextStyle(height: 1.5, color: Color(0xFFB6C9BC), fontSize: 13),
        ),
        const SizedBox(height: 24),
        ErrorNotice(auth.error),
        OutlinedButton.icon(
          onPressed: auth.busy || auth.savingProfile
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

class _ProfileStat extends StatelessWidget {
  const _ProfileStat(this.value, this.label);
  final String value, label;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: GameColors.lime,
        ),
      ),
      const SizedBox(height: 3),
      Text(label, style: const TextStyle(fontSize: 13)),
    ],
  );
}

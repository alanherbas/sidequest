import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/game_widgets.dart';

class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({super.key});
  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _email;
  final _password = TextEditingController();
  @override
  void initState() {
    super.initState();
    final user = context.read<AuthViewModel>().user!;
    _name = TextEditingController(text: user.username);
    _email = TextEditingController(text: user.email);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final saved = await context.read<AuthViewModel>().updateProfile(
      _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (mounted && saved) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final changingEmail =
        _email.text.trim().toLowerCase() != auth.user?.email.toLowerCase();
    return PopScope(
      canPop: !auth.savingProfile,
      child: AlertDialog(
        title: const Text('Editar cuenta'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _name,
                    enabled: !auth.savingProfile,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de explorador',
                    ),
                    validator: Validators.name,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    enabled: !auth.savingProfile,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                    ),
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    onChanged: (_) => setState(() {}),
                  ),
                  if (changingEmail) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'El nuevo correo se activará al confirmar el enlace que recibirás. Para solicitarlo, confirma tu contraseña actual.',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      enabled: !auth.savingProfile,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña actual',
                      ),
                      validator: (value) => value?.isNotEmpty == true
                          ? null
                          : 'Escribe tu contraseña actual.',
                    ),
                  ],
                  ErrorNotice(auth.profileSaveError),
                  if (auth.savingProfile) const LinearProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: auth.savingProfile
                ? null
                : () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: auth.savingProfile ? null : _save,
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

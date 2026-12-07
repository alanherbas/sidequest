import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/game_widgets.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key, this.register = false});
  final bool register;
  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _password = TextEditingController(),
      _confirm = TextEditingController();
  bool _obscure = true;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await context.read<AuthViewModel>().submit(
      email: _email.text,
      password: _password.text,
      username: widget.register ? _name.text : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: GameColors.lime,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.explore,
                              color: GameColors.dark,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'SIDEQUEST',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 26,
                              letterSpacing: -1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      SectionHeader(
                        eyebrow: 'Tu próxima aventura empieza aquí',
                        title: widget.register
                            ? 'CREA TU\nHISTORIA.'
                            : 'EL MUNDO\nTE ESPERA.',
                        subtitle: 'La vida real es un mundo abierto.\nCada día puede ser una nueva misión secundaria.',
                      ),
                      const SizedBox(height: 28),
                      if (widget.register) ...[
                        TextFormField(
                          controller: _name,
                          enabled: !auth.busy,
                          validator: Validators.name,
                          textCapitalization: TextCapitalization.words,
                          maxLength: 60,
                          autofillHints: const [AutofillHints.name],
                          decoration: const InputDecoration(
                            labelText: 'Nombre de explorador',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: _email,
                        enabled: !auth.busy,
                        validator: Validators.email,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'Correo electrónico',
                          prefixIcon: Icon(Icons.alternate_email),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _password,
                        enabled: !auth.busy,
                        validator: widget.register
                            ? Validators.password
                            : (v) => (v?.isEmpty ?? true)
                                  ? 'Escribe tu contraseña.'
                                  : null,
                        obscureText: _obscure,
                        autocorrect: false,
                        enableSuggestions: false,
                        autofillHints: [
                          widget.register
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _obscure
                                ? 'Mostrar contraseña'
                                : 'Ocultar contraseña',
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      if (widget.register) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _confirm,
                          enabled: !auth.busy,
                          obscureText: _obscure,
                          autocorrect: false,
                          enableSuggestions: false,
                          validator: (v) => v != _password.text
                              ? 'Las contraseñas no coinciden.'
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'Confirmar contraseña',
                            prefixIcon: Icon(Icons.lock_outline),
                          ),
                        ),
                      ],
                      ErrorNotice(auth.error),
                      const SizedBox(height: 10),
                      GameButton(
                        label: widget.register
                            ? 'CREAR MI CUENTA'
                            : 'INICIAR AVENTURA',
                        busy: auth.busy,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: auth.busy
                            ? null
                            : () => context.go(
                                widget.register ? '/login' : '/register',
                              ),
                        child: Text(
                          widget.register
                              ? 'Ya tengo cuenta · Iniciar sesión'
                              : 'Soy nuevo · Crear cuenta',
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../services/image_picker_service.dart';
import '../../viewmodels/progress_viewmodel.dart';
import '../../widgets/game_widgets.dart';

class CompleteQuestView extends StatefulWidget {
  const CompleteQuestView({super.key, required this.questId});
  final String questId;
  @override
  State<CompleteQuestView> createState() => _CompleteQuestViewState();
}

class _CompleteQuestViewState extends State<CompleteQuestView> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  final _images = <PickedImage>[];
  bool _picking = false;
  String? _error;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      final images = await context.read<ImagePickerService>().pickMany(
        limit: 5 - _images.length,
      );
      if (mounted) setState(() => _images.addAll(images));
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Selecciona hasta 5 fotos JPG, PNG o WebP, de máximo 5 MB cada una.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _complete() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('¿Completar esta misión?'),
        content: const Text(
          'Tu experiencia quedará guardada en este dispositivo y la misión pasará a completadas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('VOLVER'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('SÍ, COMPLETAR'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final vm = context.read<ProgressViewModel>();
    final item = vm.entry(widget.questId);
    if (item == null) return;
    final success = await vm.finish(item.quest, _text.text, _images);
    if (mounted && success) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProgressViewModel>();
    final item = vm.entry(widget.questId);
    final disabled = vm.busy || _picking;
    return PopScope(
      canPop: !disabled,
      child: Scaffold(
        appBar: AppBar(title: const Text('Registrar mi experiencia')),
        body: item == null
            ? const Center(child: Text('Esta misión no está en tu registro.'))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(
                        title: item.quest.title,
                        subtitle: 'Cuéntanos cómo viviste esta misión.',
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _text,
                        enabled: !disabled,
                        minLines: 5,
                        maxLines: 9,
                        maxLength: 2000,
                        decoration: const InputDecoration(
                          labelText: 'Mi experiencia *',
                          hintText: '¿Qué hiciste, descubriste o disfrutaste?',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Escribe tu experiencia para completar la misión.'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      const Text('Fotografías opcionales · hasta 5'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (var i = 0; i < _images.length; i++)
                            SizedBox(
                              width: 130,
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.memory(
                                      _images[i].bytes,
                                      width: 130,
                                      height: 110,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: disabled
                                        ? null
                                        : () => setState(
                                            () => _images.removeAt(i),
                                          ),
                                    child: Text('Quitar foto ${i + 1}'),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (_images.length < 5)
                        OutlinedButton.icon(
                          onPressed: disabled ? null : _pick,
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          label: Text(
                            _picking
                                ? 'ABRIENDO GALERÍA…'
                                : 'ADJUNTAR FOTOGRAFÍAS',
                          ),
                        ),
                      const Text(
                        'Tu relato y tus fotos son privados y se guardan en este dispositivo.',
                        style: TextStyle(fontSize: 12),
                      ),
                      ErrorNotice(_error ?? vm.error),
                      const SizedBox(height: 24),
                      OutlinedButton(
                        onPressed: disabled ? null : () => context.pop(),
                        child: const Text('VOLVER'),
                      ),
                      const SizedBox(height: 12),
                      GameButton(
                        label: 'COMPLETAR MISIÓN',
                        icon: Icons.check_circle_outline,
                        busy: vm.busy,
                        onPressed: _picking ? null : _complete,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

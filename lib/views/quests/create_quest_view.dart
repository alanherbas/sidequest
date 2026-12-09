import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/utils/validators.dart';
import '../../models/quest.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/create_quest_viewmodel.dart';
import '../../widgets/game_widgets.dart';

class CreateQuestView extends StatefulWidget {
  const CreateQuestView({super.key});
  @override
  State<CreateQuestView> createState() => _CreateQuestViewState();
}

class _CreateQuestViewState extends State<CreateQuestView> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController(),
      _description = TextEditingController();
  @override
  void initState() {
    super.initState();
    final draft = context.read<CreateQuestViewModel>();
    _title.text = draft.titleText;
    _description.text = draft.descriptionText;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CreateQuestViewModel>().recoverImage();
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (!_form.currentState!.validate()) return;
    final user = context.read<AuthViewModel>().user;
    if (user == null) return;
    FocusScope.of(context).unfocus();
    final vm = context.read<CreateQuestViewModel>();
    final quest = await vm.publish(user, _title.text, _description.text);
    if (!mounted || quest == null) return;
    final editing = vm.editingQuest != null;
    vm.reset();
    _title.clear();
    _description.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          editing
              ? 'Cambios guardados en la nube.'
              : '¡Misión publicada y confirmada en la nube!',
        ),
      ),
    );
    if (editing) {
      context.pop();
      return;
    }
    context.go('/explore');
    context.push('/quest/${quest.id}');
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CreateQuestViewModel>();
    return PopScope(
      canPop: !vm.busy,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: vm.editingQuest == null
                    ? 'Crea una misión'
                    : 'Editar misión',
                subtitle: vm.editingQuest == null
                    ? 'Comparte un lugar y una experiencia.'
                    : 'Actualiza los datos de tu publicación.',
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _title,
                enabled: !vm.busy,
                validator: Validators.title,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (value) {
                  vm.titleText = value;
                  vm.edited();
                },
                decoration: const InputDecoration(
                  labelText: 'Título de la misión',
                  hintText: 'Ej. Sobre las nubes',
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _description,
                enabled: !vm.busy,
                validator: Validators.description,
                minLines: 4,
                maxLines: 7,
                maxLength: 1500,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (value) {
                  vm.descriptionText = value;
                  vm.edited();
                },
                decoration: const InputDecoration(
                  labelText: 'Objetivo y descripción',
                  hintText: '¿Qué debe hacer el explorador? Incluye referencias del lugar y recomendaciones.',
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<QuestCategory>(
                initialValue: vm.category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: QuestCategory.values
                    .map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                    )
                    .toList(),
                onChanged: vm.busy
                    ? null
                    : (c) {
                        if (c != null) vm.chooseCategory(c);
                      },
              ),
              const SizedBox(height: 20),
              if (vm.image != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    vm.image!.bytes,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              if (vm.image == null && vm.imageUrl != null)
                QuestImage(url: vm.imageUrl!),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: vm.busy || vm.picking ? null : vm.pickImage,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(
                  vm.picking
                      ? 'ABRIENDO GALERÍA…'
                      : vm.image == null && vm.imageUrl == null
                      ? 'ELEGIR FOTOGRAFÍA'
                      : 'CAMBIAR FOTOGRAFÍA',
                ),
              ),
              const Text(
                'JPG, PNG o WebP · máximo 5 MB. Usa una foto propia o con permiso.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: vm.busy
                    ? null
                    : () async {
                        final query = vm.latitude == null
                            ? ''
                            : '?lat=${vm.latitude}&lon=${vm.longitude}';
                        final point = await context.push<LatLng>(
                          '/select-location$query',
                        );
                        if (mounted && point != null) {
                          vm.chooseLocation(point.latitude, point.longitude);
                        }
                      },
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text(
                  vm.latitude == null
                      ? 'SELECCIONAR UBICACIÓN'
                      : 'CAMBIAR UBICACIÓN',
                ),
              ),
              if (vm.latitude != null)
                Text(
                  'Ubicación: ${vm.latitude!.toStringAsFixed(5)}, ${vm.longitude!.toStringAsFixed(5)}',
                ),
              ErrorNotice(vm.error),
              if (vm.busy) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Text(vm.stage),
              ],
              const SizedBox(height: 20),
              GameButton(
                label: vm.editingQuest == null
                    ? 'PUBLICAR MISIÓN'
                    : 'GUARDAR CAMBIOS',
                busy: vm.busy,
                icon: Icons.upload_rounded,
                onPressed: vm.picking ? null : _publish,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

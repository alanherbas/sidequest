import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/progress_viewmodel.dart';
import '../../models/quest.dart';
import '../../widgets/game_widgets.dart';

class ExperienceView extends StatelessWidget {
  const ExperienceView({super.key, required this.questId});
  final String questId;
  @override
  Widget build(BuildContext context) {
    final item = context.watch<ProgressViewModel>().entry(questId);
    return Scaffold(
      appBar: AppBar(title: const Text('Mi experiencia')),
      body: item == null || item.status != QuestStatus.completed
          ? const Center(
              child: Text('No hay una experiencia completada en esta cuenta.'),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SectionHeader(title: item.quest.title),
                const SizedBox(height: 24),
                SelectableText(
                  item.experience?.isNotEmpty == true ? item.experience! : 'Esta misión se completó antes de incorporar el registro de experiencias.',
                  style: const TextStyle(fontSize: 17, height: 1.6),
                ),
                const SizedBox(height: 20),
                for (var i = 0; i < item.photoPaths.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Semantics(
                      label: 'Fotografía ${i + 1}',
                      child: InkWell(
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (dialog) => Dialog(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: InteractiveViewer(
                                    child: _photo(item.photoPaths[i]),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(dialog),
                                  child: const Text('CERRAR'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _photo(item.photoPaths[i]),
                        ),
                      ),
                    ),
                  ),
                if (item.photoPaths.isEmpty)
                  const Text('No adjuntaste fotografías.'),
                const SizedBox(height: 12),
                const Text(
                  'Experiencia privada guardada en este dispositivo.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
    );
  }

  Widget _photo(String path) => Image.file(
    File(path),
    fit: BoxFit.contain,
    errorBuilder: (_, error, stack) => const Padding(
      padding: EdgeInsets.all(24),
      child: Text('Esta fotografía ya no está disponible en el dispositivo.'),
    ),
  );
}

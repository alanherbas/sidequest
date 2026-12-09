import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/create_quest_viewmodel.dart';
import '../../viewmodels/quest_viewmodel.dart';
import '../../core/utils/app_error.dart';
import 'create_quest_view.dart';

class EditQuestView extends StatefulWidget {
  const EditQuestView({super.key, required this.questId});
  final String questId;
  @override
  State<EditQuestView> createState() => _EditQuestViewState();
}

class _EditQuestViewState extends State<EditQuestView> {
  CreateQuestViewModel? _editor;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final source = context.read<CreateQuestViewModel>();
    final board = context.read<QuestViewModel>();
    try {
      final quest = await board.find(widget.questId);
      if (!mounted) return;
      if (quest == null ||
          quest.createdBy != context.read<AuthViewModel>().user?.uid) {
        setState(
          () => _error = 'Esta publicación no está disponible para editar.',
        );
        return;
      }
      final editor = CreateQuestViewModel(
        source.quests,
        source.images,
        source.picker,
      )..loadQuest(quest);
      setState(() => _editor = editor);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    }
  }

  @override
  void dispose() {
    _editor?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Editar publicación')),
    body: _error != null
        ? Center(child: Text(_error!))
        : _editor == null
        ? const Center(child: CircularProgressIndicator())
        : ChangeNotifierProvider.value(
            value: _editor!,
            child: const CreateQuestView(),
          ),
  );
}

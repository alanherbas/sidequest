import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'repositories/contracts.dart';
import 'routes/app_router.dart';
import 'services/image_picker_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/create_quest_viewmodel.dart';
import 'viewmodels/progress_viewmodel.dart';
import 'viewmodels/quest_viewmodel.dart';

class SideQuestApp extends StatefulWidget {
  const SideQuestApp({
    super.key,
    required this.auth,
    required this.quests,
    required this.progress,
    required this.images,
    required this.picker,
  });
  final AuthRepository auth;
  final QuestRepository quests;
  final ProgressRepository progress;
  final ImageRepository images;
  final ImagePickerService picker;
  @override
  State<SideQuestApp> createState() => _SideQuestAppState();
}

class _SideQuestAppState extends State<SideQuestApp> {
  late final AuthViewModel _auth;
  late final QuestViewModel _quests;
  late final ProgressViewModel _progress;
  late final CreateQuestViewModel _create;
  late final GoRouter _router;
  String? _lastUid;
  @override
  void initState() {
    super.initState();
    _auth = AuthViewModel(widget.auth);
    _quests = QuestViewModel(widget.quests);
    _progress = ProgressViewModel(widget.progress);
    _create = CreateQuestViewModel(widget.quests, widget.images, widget.picker);
    _auth.addListener(_sessionChanged);
    _router = buildRouter(_auth);
  }

  void _sessionChanged() {
    final uid = _auth.user?.uid;
    if (uid == _lastUid) return;
    _lastUid = uid;
    _quests.bind(uid);
    _progress.bind(uid);
    _create.reset();
  }

  @override
  void dispose() {
    _auth.removeListener(_sessionChanged);
    _router.dispose();
    _auth.dispose();
    _quests.dispose();
    _progress.dispose();
    _create.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: _auth),
      ChangeNotifierProvider.value(value: _quests),
      ChangeNotifierProvider.value(value: _progress),
      ChangeNotifierProvider.value(value: _create),
    ],
    child: MaterialApp.router(
      title: 'SideQuest',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: _router,
    ),
  );
}

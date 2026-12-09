import 'dart:async';

import '../core/utils/app_error.dart';
import '../models/quest.dart';
import '../repositories/contracts.dart';
import 'base_viewmodel.dart';

class QuestViewModel extends BaseViewModel {
  QuestViewModel(this.repository);
  final QuestRepository repository;
  StreamSubscription<List<Quest>>? _subscription;
  String? _uid;
  int _generation = 0;
  List<Quest> quests = const [];
  bool loading = false;
  String? error;
  String? mutationError, deletingId;
  Future<bool> deleteQuest(Quest quest) async {
    if (deletingId != null || quest.createdBy != _uid) return false;
    final generation = _generation;
    deletingId = quest.id;
    mutationError = null;
    notifyListeners();
    try {
      await repository.delete(quest.id);
      if (generation != _generation) return false;
      quests = quests.where((q) => q.id != quest.id).toList();
      return true;
    } catch (e) {
      if (generation == _generation) mutationError = friendlyError(e);
      return false;
    } finally {
      deletingId = null;
      notifyListeners();
    }
  }

  void bind(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    ++_generation;
    _subscription?.cancel();
    _subscription = null;
    quests = const [];
    error = null;
    mutationError = null;
    loading = uid != null;
    if (uid != null) _listen();
    notifyListeners();
  }

  void _listen() {
    final generation = _generation;
    _subscription = repository.watch().listen(
      (items) {
        if (generation != _generation) return;
        quests = items;
        loading = false;
        error = null;
        notifyListeners();
      },
      onError: (Object e) {
        if (generation != _generation) return;
        error = friendlyError(e);
        loading = false;
        notifyListeners();
      },
    );
  }

  void retry() {
    if (_uid == null) return;
    ++_generation;
    _subscription?.cancel();
    loading = true;
    error = null;
    _listen();
    notifyListeners();
  }

  Quest? byId(String id) {
    for (final quest in quests) {
      if (quest.id == id) return quest;
    }
    return null;
  }

  Future<Quest?> find(String id) async => byId(id) ?? await repository.find(id);
  @override
  void dispose() {
    ++_generation;
    _subscription?.cancel();
    super.dispose();
  }
}

import '../core/utils/app_error.dart';
import '../models/quest.dart';
import '../repositories/contracts.dart';
import 'base_viewmodel.dart';

class ProgressViewModel extends BaseViewModel {
  ProgressViewModel(this.repository);
  final ProgressRepository repository;
  String? _uid;
  int _generation = 0;
  List<UserQuest> entries = const [];
  bool loading = false, busy = false;
  String? error;
  int get activeCount =>
      entries.where((e) => e.status == QuestStatus.active).length;
  int get completedCount =>
      entries.where((e) => e.status == QuestStatus.completed).length;
  QuestStatus status(String id) {
    for (final e in entries) {
      if (e.quest.id == id) return e.status;
    }
    return QuestStatus.available;
  }

  Quest? localQuest(String id) {
    for (final e in entries) {
      if (e.quest.id == id) return e.quest;
    }
    return null;
  }

  void bind(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    ++_generation;
    entries = const [];
    error = null;
    busy = false;
    if (uid != null) {
      refresh();
    } else {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    final uid = _uid, generation = _generation;
    if (uid == null) return;
    loading = true;
    notifyListeners();
    try {
      final result = await repository.list(uid);
      if (generation == _generation) {
        entries = result;
        error = null;
      }
    } catch (e) {
      if (generation == _generation) error = friendlyError(e);
    } finally {
      if (generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> act(Quest quest) async {
    final uid = _uid, generation = _generation;
    if (uid == null || busy || loading) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final state = status(quest.id);
      if (state == QuestStatus.available) {
        await repository.accept(uid, quest);
      } else if (state == QuestStatus.active) {
        final changed = await repository.complete(uid, quest.id);
        if (!changed) {
          throw const AppException(
            'Esta misión ya cambió. Actualiza el registro.',
          );
        }
      } else {
        return false;
      }
      final result = await repository.list(uid);
      if (generation != _generation) return false;
      entries = result;
      return true;
    } catch (e) {
      if (generation == _generation) error = friendlyError(e);
      return false;
    } finally {
      if (generation == _generation) {
        busy = false;
        notifyListeners();
      }
    }
  }
}

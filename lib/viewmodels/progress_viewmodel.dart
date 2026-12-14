import '../core/utils/app_error.dart';
import '../models/quest.dart';
import '../repositories/contracts.dart';
import 'base_viewmodel.dart';
import '../services/experience_photo_service.dart';
import '../services/image_picker_service.dart';

class ProgressViewModel extends BaseViewModel {
  ProgressViewModel(this.repository, {ExperiencePhotoService? photos})
    : photos = photos ?? ExperiencePhotoService();
  final ExperiencePhotoService photos;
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

  UserQuest? entry(String id) {
    for (final item in entries) {
      if (item.quest.id == id) return item;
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

  Future<bool> cancel(Quest quest) => _change(quest, cancel: true);

  Future<bool> finish(
    Quest quest,
    String experience,
    List<PickedImage> images,
  ) => _change(quest, experience: experience, images: images);

  Future<bool> _change(
    Quest quest, {
    bool cancel = false,
    String experience = '',
    List<PickedImage> images = const [],
  }) async {
    final uid = _uid, generation = _generation;
    if (uid == null ||
        busy ||
        loading ||
        status(quest.id) != QuestStatus.active) {
      return false;
    }
    if (!cancel &&
        (experience.trim().isEmpty ||
            experience.trim().length > 2000 ||
            images.length > 5)) {
      error = 'Escribe tu experiencia y adjunta hasta 5 fotos opcionales.';
      notifyListeners();
      return false;
    }
    busy = true;
    error = null;
    notifyListeners();
    var paths = <String>[];
    var committed = false;
    try {
      if (!cancel) paths = await photos.save(uid, images);
      if (generation != _generation) return false;
      committed = cancel
          ? await repository.cancel(uid, quest.id)
          : await repository.complete(
              uid,
              quest.id,
              experience: experience,
              photoPaths: paths,
            );
      if (!committed) {
        throw const AppException(
          'Esta misión ya cambió. Actualiza el registro.',
        );
      }
      final result = await repository.list(uid);
      if (generation != _generation) return false;
      entries = result;
      return true;
    } catch (e) {
      if (generation == _generation) error = friendlyError(e);
      return false;
    } finally {
      if (!committed) await photos.discard(paths);
      if (generation == _generation) {
        busy = false;
        notifyListeners();
      }
    }
  }
}

import '../core/utils/app_error.dart';
import '../core/utils/validators.dart';
import '../models/explorer.dart';
import '../models/quest.dart';
import '../repositories/contracts.dart';
import '../services/image_picker_service.dart';
import 'base_viewmodel.dart';

class CreateQuestViewModel extends BaseViewModel {
  CreateQuestViewModel(this.quests, this.images, this.picker);
  final QuestRepository quests;
  final ImageRepository images;
  final ImagePickerService picker;
  PickedImage? image;
  double? latitude, longitude;
  QuestCategory category = QuestCategory.exploration;
  String? error, imageUrl, draftId;
  bool busy = false, picking = false;
  String stage = '';
  String titleText = '', descriptionText = '';
  bool _attempted = false;
  int _generation = 0;
  Quest? editingQuest;
  void loadQuest(Quest quest) {
    reset();
    editingQuest = quest;
    titleText = quest.title;
    descriptionText = quest.description;
    category = quest.category;
    latitude = quest.latitude;
    longitude = quest.longitude;
    imageUrl = quest.imageUrl;
  }

  bool get hasDraft => image != null || latitude != null;
  bool get canEdit => !busy;
  Future<void> pickImage() async {
    if (busy || picking) return;
    picking = true;
    error = null;
    notifyListeners();
    final generation = _generation;
    try {
      final chosen = await picker.pick();
      if (generation == _generation && chosen != null) {
        image = chosen;
        imageUrl = null;
        draftId = null;
        _attempted = false;
      }
    } catch (e) {
      if (generation == _generation) error = friendlyError(e);
    } finally {
      if (generation == _generation) {
        picking = false;
        notifyListeners();
      }
    }
  }

  Future<void> recoverImage() async {
    final generation = _generation;
    try {
      final recovered = await picker.recover();
      if (generation == _generation && recovered != null) {
        image = recovered;
        notifyListeners();
      }
    } catch (e) {
      if (generation == _generation) {
        error = friendlyError(e);
        notifyListeners();
      }
    }
  }

  void chooseLocation(double lat, double lon) {
    if (busy) return;
    latitude = lat;
    longitude = lon;
    draftId = null;
    _attempted = false;
    notifyListeners();
  }

  void chooseCategory(QuestCategory value) {
    if (busy) return;
    category = value;
    draftId = null;
    _attempted = false;
    notifyListeners();
  }

  void edited() {
    if (busy) return;
    // Cambiar campos después de un envío de resultado incierto requiere un nuevo ID.
    if (_attempted) {
      draftId = null;
      _attempted = false;
    }
  }

  Future<Quest?> publish(
    Explorer user,
    String title,
    String description,
  ) async {
    if (busy || picking) return null;
    error = Validators.title(title) ?? Validators.description(description);
    if (error == null && image == null && imageUrl == null) {
      error = 'Elige una fotografía.';
    }
    if (editingQuest != null && editingQuest!.createdBy != user.uid) {
      error = 'Solo puedes editar tus propias misiones.';
    }
    if (error == null && !Validators.coordinates(latitude, longitude)) {
      error = 'Selecciona una ubicación en el mapa.';
    }
    if (error != null) {
      notifyListeners();
      return null;
    }
    final generation = _generation;
    busy = true;
    stage = imageUrl == null
        ? 'Subiendo fotografía…'
        : 'Confirmando publicación…';
    notifyListeners();
    try {
      imageUrl ??= await images.upload(image!.bytes, image!.filename);
      if (generation != _generation) return null;
      stage = 'Guardando y confirmando en la nube…';
      notifyListeners();
      draftId ??= quests.newId();
      _attempted = true;
      final original = editingQuest;
      final quest = original != null
          ? await quests.update(
              Quest(
                id: original.id,
                title: title.trim(),
                description: description.trim(),
                category: category,
                imageUrl: imageUrl!,
                latitude: latitude!,
                longitude: longitude!,
                createdBy: original.createdBy,
                creatorName: original.creatorName,
                createdAt: original.createdAt,
              ),
            )
          : await quests.publish(
              id: draftId!,
              title: title.trim(),
              description: description.trim(),
              category: category,
              imageUrl: imageUrl!,
              latitude: latitude!,
              longitude: longitude!,
              creator: user,
            );
      if (generation != _generation) return null;
      return quest;
    } catch (e) {
      if (generation == _generation) error = friendlyError(e);
      return null;
    } finally {
      if (generation == _generation) {
        busy = false;
        stage = '';
        notifyListeners();
      }
    }
  }

  void reset() {
    ++_generation;
    image = null;
    editingQuest = null;
    imageUrl = null;
    draftId = null;
    _attempted = false;
    latitude = null;
    longitude = null;
    category = QuestCategory.exploration;
    error = null;
    busy = false;
    picking = false;
    stage = '';
    titleText = '';
    descriptionText = '';
    notifyListeners();
  }
}

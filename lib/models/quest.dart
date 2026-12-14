enum QuestCategory {
  exploration('Exploración'),
  nature('Naturaleza'),
  food('Gastronomía'),
  culture('Arte y cultura'),
  wellness('Bienestar'),
  photography('Fotografía'),
  other('Otras');

  const QuestCategory(this.label);
  final String label;
  static QuestCategory parse(Object? value) => values.firstWhere(
    (c) => c.name == value || c.label == value,
    orElse: () => other,
  );
}

enum QuestStatus { available, active, completed }

class Quest {
  const Quest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.createdBy,
    required this.creatorName,
    this.createdAt,
  });
  final String id, title, description, imageUrl, createdBy, creatorName;
  final QuestCategory category;
  final double latitude, longitude;
  final DateTime? createdAt;

  factory Quest.fromMap(String id, Map<String, dynamic> data) {
    final lat = (data['latitude'] as num?)?.toDouble();
    final lon = (data['longitude'] as num?)?.toDouble();
    if (id.isEmpty ||
        lat == null ||
        lon == null ||
        !lat.isFinite ||
        !lon.isFinite ||
        lat.abs() > 90 ||
        lon.abs() > 180) {
      throw const FormatException('Coordenadas de misión inválidas.');
    }
    return Quest(
      id: id,
      title: data['title'] as String? ?? 'Sin título',
      description: data['description'] as String? ?? '',
      category: QuestCategory.parse(data['category']),
      imageUrl: data['imageUrl'] as String? ?? '',
      latitude: lat,
      longitude: lon,
      createdBy: data['createdBy'] as String? ?? '',
      creatorName: data['creatorName'] as String? ?? 'Explorador',
      createdAt: data['createdAt'] is DateTime
          ? data['createdAt'] as DateTime
          : DateTime.tryParse(data['createdAt']?.toString() ?? ''),
    );
  }
  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category.name,
    'imageUrl': imageUrl,
    'latitude': latitude,
    'longitude': longitude,
    'createdBy': createdBy,
    'creatorName': creatorName,
    'createdAt': createdAt?.toUtc().toIso8601String(),
  };
}

class UserQuest {
  const UserQuest({
    required this.quest,
    required this.userId,
    required this.status,
    required this.acceptedAt,
    this.completedAt,
    this.experience,
    this.photoPaths = const [],
  });
  final Quest quest;
  final String userId;
  final QuestStatus status;
  final DateTime acceptedAt;
  final DateTime? completedAt;
  final String? experience;
  final List<String> photoPaths;
}

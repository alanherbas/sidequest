class Validators {
  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Escribe tu correo.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
      return 'Escribe un correo válido.';
    }
    return null;
  }

  static String? password(String? value) =>
      (value?.length ?? 0) < 8 ? 'Usa al menos 8 caracteres.' : null;
  static String? name(String? value) =>
      length(value, min: 2, max: 60, field: 'nombre');
  static String? title(String? value) =>
      length(value, min: 4, max: 80, field: 'título');
  static String? description(String? value) =>
      length(value, min: 15, max: 1500, field: 'descripción');
  static String? length(
    String? value, {
    required int min,
    required int max,
    required String field,
  }) {
    final size = value?.trim().length ?? 0;
    if (size < min) return 'El $field necesita al menos $min caracteres.';
    if (size > max) return 'El $field admite hasta $max caracteres.';
    return null;
  }

  static bool coordinates(double? latitude, double? longitude) =>
      latitude != null &&
      longitude != null &&
      latitude.isFinite &&
      longitude.isFinite &&
      latitude.abs() <= 90 &&
      longitude.abs() <= 180;
}

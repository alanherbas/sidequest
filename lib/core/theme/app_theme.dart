import 'package:material_ui/material_ui.dart';

import '../../models/quest.dart';

class GameColors {
  static const lime = Color(0xFFB9F34A);
  static const dark = Color(0xFF19251F);
  static const cream = Color(0xFFF5F1E6);
  static const orange = Color(0xFFFF8844);
  static const yellow = Color(0xFFFFD653);
  static const panel = Color(0xFF24372C);
}

class AppSpacing {
  static const double page = 20;
  static const double gap = 12;
}

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorScheme: const ColorScheme.dark(
      primary: GameColors.lime,
      onPrimary: GameColors.dark,
      surface: GameColors.dark,
      onSurface: GameColors.cream,
      secondary: GameColors.orange,
    ),
    scaffoldBackgroundColor: GameColors.dark,
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.w900,
        letterSpacing: -1,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w900,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: GameColors.dark,
      foregroundColor: GameColors.cream,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: GameColors.panel,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.all(16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: GameColors.panel,
      indicatorColor: GameColors.lime,
    ),
  );
}

IconData categoryIcon(QuestCategory category) => switch (category) {
  QuestCategory.exploration => Icons.explore_outlined,
  QuestCategory.nature => Icons.park_outlined,
  QuestCategory.food => Icons.restaurant_outlined,
  QuestCategory.culture => Icons.palette_outlined,
  QuestCategory.wellness => Icons.self_improvement,
  QuestCategory.photography => Icons.photo_camera_outlined,
  QuestCategory.other => Icons.auto_awesome_outlined,
};
String statusLabel(QuestStatus status) => switch (status) {
  QuestStatus.available => 'DISPONIBLE',
  QuestStatus.active => 'EN CURSO',
  QuestStatus.completed => 'COMPLETADA',
};

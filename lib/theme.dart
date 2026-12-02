import 'package:material_ui/material_ui.dart';

/// Tema aplikasi GridLap: merah F1, font Poppins, versi terang & gelap.
class AppTheme {
  static const Color f1Red = Color(0xFFE10600); // merah khas F1
  static const String fontFamily = 'Poppins'; // sama dengan family di pubspec.yaml

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: f1Red,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    return ThemeData(
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      appBarTheme: const AppBarTheme(centerTitle: true),
    );
  }
}

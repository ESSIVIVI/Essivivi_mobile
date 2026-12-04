import 'package:material_ui/material_ui.dart';

/// Palette commune à toute l'application ESSIVIVI.
class AppColors {
  const AppColors._();

  /// Vert forêt principal (en-têtes, boutons, liens, navigation active).
  static const Color green = Color(0xFF146C3B);

  /// Fond clair de l'écran.
  static const Color background = Color(0xFFF4F7F5);

  /// Icônes et textes secondaires (navigation inactive).
  static const Color muted = Color(0xFF8A968F);

  /// Textes indicatifs / placeholders.
  static const Color hint = Color(0xFFA0ABA4);

  /// Textes gris foncé.
  static const Color textMuted = Color(0xFF6E7A73);

  /// Bordure basse des champs au repos.
  static const Color border = Color(0xFFC5CFC9);

  /// Messages d'erreur.
  static const Color danger = Color(0xFFB3261E);
}

import 'package:material_ui/material_ui.dart';

import '../../state/auth_controller.dart';
import '../../theme/app_colors.dart';

/// Demande confirmation puis ferme la session.
Future<void> confirmLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Se déconnecter'),
      content: const Text('Voulez-vous vraiment vous déconnecter ?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: const Text('Se déconnecter'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    if (!context.mounted) {
      return;
    }
    // Referme les éventuels écrans empilés avant de revenir à la connexion.
    Navigator.of(context).popUntil((route) => route.isFirst);
    await AuthController.instance.logout();
  }
}

import 'package:material_ui/material_ui.dart';

import '../../state/auth_controller.dart';
import '../../theme/app_colors.dart';

/// Accueil temporaire pour les rôles sans application mobile dédiée
/// (administrateur, gestionnaire).
class StaffHomeScreen extends StatelessWidget {
  const StaffHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthController.instance.user;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const Text(
                'Espace gestion',
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bonjour ${user?.fullName ?? ''}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "L'application mobile de gestion n'est pas encore disponible. "
                'Utilisez la version web pour administrer les clients, les '
                'livraisons et le stock.',
                style: TextStyle(fontSize: 14, height: 1.5),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () => AuthController.instance.logout(),
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Se déconnecter'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

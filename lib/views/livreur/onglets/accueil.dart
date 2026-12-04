import 'package:material_ui/material_ui.dart';

import '../../../state/auth_controller.dart';
import '../../../theme/app_colors.dart';
import '../../common/logout_confirm.dart';

/// Accueil du livreur.
class Accueil extends StatelessWidget {
  const Accueil({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthController.instance.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(user?.fullName ?? 'Accueil'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.green,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: () => confirmLogout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: const Center(child: Text('Accueil')),
    );
  }
}

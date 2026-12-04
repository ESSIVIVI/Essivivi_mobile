import 'package:material_ui/material_ui.dart';

import 'state/auth_controller.dart';
import 'theme/app_colors.dart';
import 'views/auth/connection.dart';
import 'views/client/client_nav.dart';
import 'views/common/splash_screen.dart';
import 'views/common/staff_home_screen.dart';
import 'views/livreur/livreur_nav.dart';

class EssiviviApp extends StatelessWidget {
  const EssiviviApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Essivivi',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.green),
      ),
      home: const AuthGate(),
    );
  }
}

/// Aiguillage principal : connexion, ou espace correspondant au rôle.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthController.instance;

    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        switch (auth.status) {
          case AuthStatus.initializing:
            return const SplashScreen();
          case AuthStatus.unauthenticated:
            return const Connection();
          case AuthStatus.authenticated:
            final role = auth.user?.role ?? '';
            return switch (role) {
              'client' => const ClientNav(),
              'agent' => const LivreurNav(),
              _ => const StaffHomeScreen(),
            };
        }
      },
    );
  }
}

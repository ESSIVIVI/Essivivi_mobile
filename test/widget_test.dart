import 'package:essivivi/app.dart';
import 'package:essivivi/data/token_storage.dart';
import 'package:essivivi/state/auth_controller.dart';
import 'package:essivivi/views/auth/two_factor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    AuthController.instance = AuthController(storage: MemoryTokenStorage());
  });

  testWidgets('Affiche l\'écran de connexion en français', (tester) async {
    await tester.pumpWidget(const EssiviviApp());

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Bon retour !'), findsOneWidget);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Inscription'), findsOneWidget);
    expect(find.text('Mot de passe oublié ?'), findsOneWidget);
    expect(find.text('Remember me'), findsNothing);
  });

  testWidgets('Valide les champs avant tout appel réseau', (tester) async {
    await tester.pumpWidget(const EssiviviApp());

    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    expect(find.text('Veuillez saisir votre e-mail.'), findsOneWidget);
    expect(find.text('Veuillez saisir votre mot de passe.'), findsOneWidget);
  });

  testWidgets('Ouvre l\'écran d\'inscription depuis le lien', (tester) async {
    await tester.pumpWidget(const EssiviviApp());

    await tester.tap(find.text('Inscription'));
    await tester.pumpAndSettle();

    expect(find.text('Bienvenue !'), findsOneWidget);
    expect(find.text('Prénom'), findsOneWidget);
    expect(find.text('Nom'), findsOneWidget);
    expect(find.text("Nom de l'établissement"), findsOneWidget);
    expect(find.text('Créer mon compte'), findsOneWidget);
  });

  testWidgets('Affiche l\'écran de double authentification', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TwoFactorScreen(email: 'client@essivivi.test'),
      ),
    );

    expect(find.text('Double authentification'), findsOneWidget);
    expect(find.text('Code à 6 chiffres'), findsOneWidget);
    expect(find.text('Valider le code'), findsOneWidget);
    expect(find.text('Utiliser un code de secours'), findsOneWidget);
    expect(find.text('client@essivivi.test'), findsOneWidget);
  });
}

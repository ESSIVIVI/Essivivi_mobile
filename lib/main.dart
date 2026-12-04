import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'state/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthController.instance.bootstrap();
  runApp(const EssiviviApp());
}

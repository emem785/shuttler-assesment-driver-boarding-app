import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/di/dependency_registry.dart';
import 'core/di/locator.dart';
import 'features/sync/data/engine/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  await Locator.get<SyncService>().start();
  runApp(App());
}

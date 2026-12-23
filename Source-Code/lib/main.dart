import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/local_vent_repository.dart';
import 'state/thought_dump_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = ThoughtDumpController(repository: LocalVentRepository());
  await controller.load();
  runApp(ThoughtDumpApp(controller: controller));
}

import 'package:material_ui/material_ui.dart';

import 'state/project_state_manager.dart';
import 'state/project_storage.dart';
import 'widgets/editor_screen.dart';
import 'widgets/editor_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final manager = ProjectStateManager(
    storage: SharedPreferencesProjectStorage(),
  );
  await manager.load();
  runApp(GusApp(manager: manager));
}

class GusApp extends StatelessWidget {
  const GusApp({required this.manager, super.key});

  final ProjectStateManager manager;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GUS UI Builder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: EditorColors.background,
        colorScheme: const ColorScheme.dark(
          primary: EditorColors.accent,
          surface: EditorColors.panel,
        ),
        fontFamily: 'Roboto',
        useMaterial3: false,
      ),
      home: EditorScreen(manager: manager),
    );
  }
}

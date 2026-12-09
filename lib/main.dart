import 'package:material_ui/material_ui.dart';

import 'app/audio_service.dart';
import 'app/progress_service.dart';
import 'app/theme.dart';
import 'features/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AudioService.instance.init();
  ProgressService.instance.init();
  runApp(const MaeveRunnerApp());
}

class MaeveRunnerApp extends StatefulWidget {
  const MaeveRunnerApp({super.key});

  @override
  State<MaeveRunnerApp> createState() => _MaeveRunnerAppState();
}

class _MaeveRunnerAppState extends State<MaeveRunnerApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final paused =
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden;
    AudioService.instance.handleLifecycleChange(paused);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MaeveRunner',
      debugShowCheckedModeBanner: false,
      theme: MaeveTheme.build(),
      home: const HomeScreen(),
    );
  }
}

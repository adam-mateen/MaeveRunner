import 'package:material_ui/material_ui.dart';
import 'app/theme.dart';
import 'features/home/home_screen.dart';

void main() {
  runApp(const MaeveRunnerApp());
}

class MaeveRunnerApp extends StatelessWidget {
  const MaeveRunnerApp({super.key});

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

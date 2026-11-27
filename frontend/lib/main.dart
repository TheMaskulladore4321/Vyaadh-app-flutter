
import 'package:material_ui/material_ui.dart';

import 'themes/app_theme.dart';
import '../views/splash.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const VyaadhApp());
}

class VyaadhApp extends StatelessWidget {
  const VyaadhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vyaadh',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      home: const Splash(),
    );
  }
}

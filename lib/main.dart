import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'progress.dart';
import 'screens/main_menu.dart';
import 'theme/palette.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A side-scroller plays best in landscape, full screen.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final progress = await Progress.load();
  runApp(AfkenApp(progress: progress));
}

class AfkenApp extends StatelessWidget {
  const AfkenApp({super.key, required this.progress});

  final Progress progress;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Afken ShootaZ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AfricanColors.kenteGold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: MainMenu(progress: progress),
    );
  }
}

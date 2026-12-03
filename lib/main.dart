import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/game_cubit.dart';
import 'engine/game_engine.dart';
import 'services/haptics_service.dart';
import 'services/score_storage.dart';
import 'ui/game_page.dart';

Future<void> main() async {
  // Required before using plugins (shared_preferences) ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(Merge2048App(storage: ScoreStorage(prefs)));
}

class Merge2048App extends StatelessWidget {
  const Merge2048App({super.key, required this.storage});

  final ScoreStorage storage;

  @override
  Widget build(BuildContext context) {
    // Dependencies are created here and injected, so the cubit is easy to test.
    return BlocProvider(
      create: (_) => GameCubit(
        engine: GameEngine(),
        storage: storage,
        haptics: const HapticsService(),
      ),
      child: MaterialApp(
        title: 'Merge2048',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
        home: const GamePage(),
      ),
    );
  }
}

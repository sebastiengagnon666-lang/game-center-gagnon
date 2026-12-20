import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'models/card_model.dart';
import 'models/pile.dart';
import 'models/game_state.dart';
import 'screens/menu_screen.dart';
import 'screens/hub_screen.dart';
import 'screens/game_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const TheGameApp());
}

class TheGameApp extends StatelessWidget {
  const TheGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameController(),
      child: MaterialApp(
        title: 'GAME CENTER',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF080A10),
          primaryColor: const Color(0xFFFFD783),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFD4AF37),
            secondary: Color(0xFF0A5C36),
            surface: Color(0xFF12121A),
          ),
          textTheme: GoogleFonts.cinzelTextTheme(
            ThemeData.dark().textTheme,
          ).apply(
            bodyColor: Colors.white,
            displayColor: const Color(0xFFD4AF37),
          ),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HubScreen(),
          '/the-game': (context) => const MenuScreen(),
          '/game': (context) => const GameScreen(),
        },
      ),
    );
  }
}

class GameController extends ChangeNotifier {
  final GameState state = GameState();

  void startGame(GameMode mode) {
    state.startGame(mode);
    notifyListeners();
  }

  void playCard(GameCard card, Pile pile) {
    if (state.playCard(card, pile)) {
      notifyListeners();
    }
  }

  void endTurn() {
    state.endTurn();
    notifyListeners();

    if (!state.isPlayer1Turn && state.player2 != null && state.player2!.isAI) {
      Future.delayed(const Duration(milliseconds: 900), () {
        _playAI();
      });
    }
  }

  void _playAI() {
    final moves = state.getAIMoves();
    for (final move in moves) {
      state.playCard(move['card'] as GameCard, move['pile'] as Pile);
    }
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 700), () {
      state.endTurn();
      notifyListeners();
    });
  }

  void resetToMenu() {
    state.status = GameStatus.menu;
    notifyListeners();
  }
}

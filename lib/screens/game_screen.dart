import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/game_state.dart';
import '../models/card_model.dart';
import '../models/pile.dart';
import '../widgets/game_card_widget.dart';
import '../widgets/pile_widget.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  GameCard? selectedCard;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final state = controller.state;

    if (state.status == GameStatus.won || state.status == GameStatus.lost) {
      return _buildEndScreen(context, state.status == GameStatus.won);
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A0A0F), Color(0xFF12121A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              _buildTopBar(context, state),

              // Piles
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      for (int i = 0; i < 4; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: PileWidget(
                              pile: state.piles[i],
                              onTap: selectedCard != null
                                  ? () => _tryPlay(controller, selectedCard!, state.piles[i])
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Deck info
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Pioche : ${state.deck.length} cartes',
                  style: GoogleFonts.lato(color: Colors.white38, fontSize: 13),
                ),
              ),

              // Current player info
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.isPlayer1Turn ? 'Ton tour' : 'Tour de l\'IA',
                      style: GoogleFonts.cinzel(
                        color: const Color(0xFFD4AF37),
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Joue au moins ${state.minCardsToPlay} carte(s)',
                      style: GoogleFonts.lato(color: Colors.white60, fontSize: 13),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Player hand
              Expanded(
                flex: 2,
                child: _buildHand(controller, state),
              ),

              // End turn button
              if (state.isPlayer1Turn)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() => selectedCard = null);
                        controller.endTurn();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'TERMINER LE TOUR',
                        style: GoogleFonts.cinzel(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, GameState state) {
    String modeText = switch (state.mode) {
      GameMode.cooperative => 'COOPÉRATIF',
      GameMode.solo => 'SOLO',
      GameMode.competitive => 'COMPÉTITIF',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              context.read<GameController>().resetToMenu();
              Navigator.of(context).pushReplacementNamed('/');
            },
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFFD4AF37)),
          ),
          Expanded(
            child: Text(
              modeText,
              textAlign: TextAlign.center,
              style: GoogleFonts.cinzel(
                color: const Color(0xFFD4AF37),
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 3,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildHand(GameController controller, GameState state) {
    final hand = state.player1.hand;

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: hand.length,
      itemBuilder: (context, index) {
        final card = hand[index];
        final isSelected = selectedCard == card;

        return GestureDetector(
          onTap: state.isPlayer1Turn
              ? () {
                  setState(() {
                    selectedCard = isSelected ? null : card;
                  });
                }
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: EdgeInsets.only(
              right: 8,
              bottom: isSelected ? 12 : 0,
              top: isSelected ? 0 : 12,
            ),
            child: GameCardWidget(
              card: card,
              isSelected: isSelected,
            ),
          ),
        );
      },
    );
  }

  void _tryPlay(GameController controller, GameCard card, Pile pile) {
    if (controller.state.playCard(card, pile)) {
      setState(() => selectedCard = null);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Coup impossible sur cette pile'),
          backgroundColor: Colors.red.shade800,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Widget _buildEndScreen(BuildContext context, bool won) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0A0F), Color(0xFF12121A)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                won ? Icons.emoji_events_rounded : Icons.heart_broken_rounded,
                size: 80,
                color: won ? const Color(0xFFD4AF37) : Colors.redAccent,
              ),
              const SizedBox(height: 24),
              Text(
                won ? 'VICTOIRE !' : 'DÉFAITE...',
                style: GoogleFonts.cinzel(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: won ? const Color(0xFFD4AF37) : Colors.redAccent,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                won
                    ? 'Vous avez joué toutes les cartes !'
                    : 'Plus aucun coup possible...',
                style: GoogleFonts.lato(color: Colors.white60, fontSize: 16),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () {
                  context.read<GameController>().resetToMenu();
                  Navigator.of(context).pushReplacementNamed('/');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'RETOUR AU MENU',
                  style: GoogleFonts.cinzel(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

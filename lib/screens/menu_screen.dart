import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/game_state.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A0A0F),
              Color(0xFF12121A),
              Color(0xFF0A0A0F),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo / Title
                  Text(
                    'THE GAME',
                    style: GoogleFonts.cinzel(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFD4AF37),
                      letterSpacing: 8,
                      shadows: [
                        Shadow(
                          color: const Color(0xFFD4AF37).withOpacity(0.5),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Le jeu de cartes ultime',
                    style: GoogleFonts.lato(
                      fontSize: 16,
                      color: Colors.white54,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 60),

                  // Mode buttons
                  _ModeButton(
                    title: 'A  •  COOPÉRATIF',
                    subtitle: 'Joue avec l\'IA partenaire',
                    icon: Icons.people_alt_rounded,
                    onTap: () => _start(context, GameMode.cooperative),
                  ),
                  const SizedBox(height: 16),
                  _ModeButton(
                    title: 'B  •  SOLO',
                    subtitle: 'Toi contre les piles',
                    icon: Icons.person_rounded,
                    onTap: () => _start(context, GameMode.solo),
                  ),
                  const SizedBox(height: 16),
                  _ModeButton(
                    title: 'C  •  COMPÉTITIF',
                    subtitle: 'Toi vs IA adversaire',
                    icon: Icons.sports_esports_rounded,
                    onTap: () => _start(context, GameMode.competitive),
                  ),

                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: () => _showRules(context),
                    icon: const Icon(Icons.menu_book_rounded, size: 19),
                    label: const Text('RÈGLEMENTS'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFD4AF37),
                      side: BorderSide(color: const Color(0xFFD4AF37).withOpacity(0.45)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pushReplacementNamed('/'),
                    icon: const Icon(Icons.grid_view_rounded, size: 17),
                    label: const Text('RETOUR À LA COLLECTION'),
                    style: TextButton.styleFrom(foregroundColor: Colors.white54),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Noir & Or Edition',
                    style: GoogleFonts.lato(
                      fontSize: 12,
                      color: Colors.white24,
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showRules(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF171923),
        title: Text('RÈGLEMENTS — THE GAME', style: GoogleFonts.cinzel(color: const Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text(
            'OBJECTIF\nJouer toutes les cartes de la pioche et de votre main sur les quatre piles.\n\n'
            'MISE EN PLACE\nLes cartes numérotées de 2 à 99 sont mélangées. Deux piles montantes commencent à 1 et deux piles descendantes commencent à 100.\n\n'
            'COMMENT JOUER\nÀ ton tour, sélectionne une carte de ta main puis touche une pile où elle peut être placée. Sur une pile montante, il faut normalement jouer un nombre plus élevé. Sur une pile descendante, il faut normalement jouer un nombre plus bas.\n\n'
            'LE RETOUR DE 10\nTu peux revenir exactement de 10 : sur une pile montante, jouer une carte exactement 10 plus petite que la carte du dessus; sur une pile descendante, jouer une carte exactement 10 plus grande.\n\n'
            'FIN DU TOUR\nDans cette version, tu dois jouer au moins deux cartes avant de terminer ton tour lorsque c’est possible. La main est ensuite complétée avec la pioche.\n\n'
            'VICTOIRE ET DÉFAITE\nLa victoire est obtenue lorsque toutes les cartes sont jouées. La partie est perdue lorsqu’aucun coup légal ne permet de respecter le minimum de cartes à jouer.\n\n'
            'Cette version numérique utilise les règles intégrées au jeu actuel; certaines règles peuvent différer selon l’édition officielle.',
            style: GoogleFonts.lato(color: Colors.white.withOpacity(.86), height: 1.45, fontSize: 13),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('FERMER'))],
      ),
    );
  }

  void _start(BuildContext context, GameMode mode) {
    final controller = context.read<GameController>();
    controller.startGame(mode);
    Navigator.of(context).pushReplacementNamed('/game');
  }
}

class _ModeButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ModeButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFD4AF37).withOpacity(0.4),
              width: 1.5,
            ),
            gradient: LinearGradient(
              colors: [
                const Color(0xFFD4AF37).withOpacity(0.08),
                Colors.transparent,
              ],
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFD4AF37), size: 32),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.cinzel(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFD4AF37),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.lato(
                        fontSize: 13,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Color(0xFFD4AF37),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

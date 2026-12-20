import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/pile.dart';

class PileWidget extends StatelessWidget {
  final Pile pile;
  final VoidCallback? onTap;

  const PileWidget({
    super.key,
    required this.pile,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAscending = pile.type == PileType.ascending;
    final top = pile.topValue;
    final hasCards = pile.cards.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1A1A24),
              const Color(0xFF0D0D14),
            ],
          ),
          border: Border.all(
            color: onTap != null
                ? const Color(0xFFD4AF37).withOpacity(0.7)
                : const Color(0xFFD4AF37).withOpacity(0.25),
            width: onTap != null ? 2 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              color: const Color(0xFFD4AF37).withOpacity(0.7),
              size: 22,
            ),
            const SizedBox(height: 8),
            Text(
              hasCards ? top.toString() : (isAscending ? '1' : '100'),
              style: GoogleFonts.cinzel(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: hasCards
                    ? const Color(0xFFD4AF37)
                    : const Color(0xFFD4AF37).withOpacity(0.35),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isAscending ? 'CROISSANTE' : 'DÉCROISSANTE',
              style: GoogleFonts.lato(
                fontSize: 9,
                color: Colors.white38,
                letterSpacing: 1,
              ),
            ),
            if (hasCards)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${pile.cards.length}',
                  style: GoogleFonts.lato(
                    fontSize: 11,
                    color: Colors.white24,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

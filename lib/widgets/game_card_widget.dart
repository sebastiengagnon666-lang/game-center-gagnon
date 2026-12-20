import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/card_model.dart';

class GameCardWidget extends StatelessWidget {
  final GameCard card;
  final bool isSelected;
  final double width;
  final double height;

  const GameCardWidget({
    super.key,
    required this.card,
    this.isSelected = false,
    this.width = 72,
    this.height = 110,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1A24),
            Color(0xFF0D0D14),
          ],
        ),
        border: Border.all(
          color: isSelected
              ? const Color(0xFFD4AF37)
              : const Color(0xFFD4AF37).withOpacity(0.35),
          width: isSelected ? 2.5 : 1.2,
        ),
        boxShadow: [
          if (isSelected)
            BoxShadow(
              color: const Color(0xFFD4AF37).withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Corner arrows
          Positioned(
            top: 6,
            left: 6,
            child: Icon(
              Icons.arrow_upward_rounded,
              size: 12,
              color: const Color(0xFFD4AF37).withOpacity(0.5),
            ),
          ),
          Positioned(
            bottom: 6,
            right: 6,
            child: Icon(
              Icons.arrow_downward_rounded,
              size: 12,
              color: const Color(0xFFD4AF37).withOpacity(0.5),
            ),
          ),

          // Number
          Center(
            child: Text(
              card.value.toString(),
              style: GoogleFonts.cinzel(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFD4AF37),
                shadows: [
                  Shadow(
                    color: const Color(0xFFD4AF37).withOpacity(0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

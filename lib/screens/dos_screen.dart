import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// DOS — version simplifiée (voisin d’Uno). Couleurs + nombres, objectif : vider sa main.

enum DosColor { rouge, bleu, vert, jaune }

class DosCard {
  final DosColor color;
  final int value; // 1-10, 0 = special simple
  const DosCard(this.color, this.value);
  bool match(DosCard top) => color == top.color || value == top.value;
}

class DosScreen extends StatefulWidget {
  const DosScreen({super.key});
  @override
  State<DosScreen> createState() => _DosScreenState();
}

class _DosScreenState extends State<DosScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<DosCard> deck, hand, aiHand;
  late DosCard top;
  bool playerTurn = true, over = false;
  String status = 'À toi de jouer';

  @override
  void initState() {
    super.initState();
    _new();
  }

  List<DosCard> _build() {
    final d = <DosCard>[];
    for (final c in DosColor.values) {
      for (var v = 1; v <= 10; v++) {
        d.add(DosCard(c, v));
        d.add(DosCard(c, v));
      }
    }
    d.shuffle(_random);
    return d;
  }

  void _new() {
    deck = _build();
    hand = []; aiHand = [];
    for (var i = 0; i < 7; i++) { hand.add(deck.removeLast()); aiHand.add(deck.removeLast()); }
    top = deck.removeLast();
    playerTurn = true; over = false;
    status = 'À toi de jouer';
    setState(() {});
  }

  Color _col(DosColor c) {
    switch (c) {
      case DosColor.rouge: return const Color(0xFFE53935);
      case DosColor.bleu: return const Color(0xFF1E88E5);
      case DosColor.vert: return const Color(0xFF43A047);
      case DosColor.jaune: return const Color(0xFFFDD835);
    }
  }

  void _play(int i) {
    if (!playerTurn || over) return;
    final c = hand[i];
    if (!c.match(top)) return;
    setState(() {
      hand.removeAt(i);
      top = c;
      if (hand.isEmpty) { over = true; status = 'Tu as gagné !'; return; }
      playerTurn = false; status = 'Tour de l’IA…';
    });
    Future.delayed(const Duration(milliseconds: 700), _ai);
  }

  void _draw() {
    if (!playerTurn || over || deck.isEmpty) return;
    setState(() {
      hand.add(deck.removeLast());
      playerTurn = false; status = 'Tour de l’IA…';
    });
    Future.delayed(const Duration(milliseconds: 700), _ai);
  }

  void _ai() {
    if (over) return;
    final idx = aiHand.indexWhere((c) => c.match(top));
    setState(() {
      if (idx >= 0) {
        top = aiHand.removeAt(idx);
        if (aiHand.isEmpty) { over = true; status = 'L’IA a gagné'; return; }
      } else if (deck.isNotEmpty) {
        aiHand.add(deck.removeLast());
      }
      playerTurn = true; status = 'À toi de jouer';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('DOS', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(padding: const EdgeInsets.all(12), child: Text(status, style: const TextStyle(color: Colors.white70))),
            Text('IA : ${aiHand.length} cartes', style: TextStyle(color: _gold)),
            const Spacer(),
            _card(top, large: true),
            const Spacer(),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: hand.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(onTap: () => _play(i), child: _card(hand[i])),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Expanded(child: OutlinedButton(onPressed: _draw, style: OutlinedButton.styleFrom(foregroundColor: _gold), child: const Text('PIOCHER'))),
                if (over) ...[const SizedBox(width: 10), Expanded(child: FilledButton(onPressed: _new, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black), child: const Text('RECOMMENCER')))],
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(DosCard c, {bool large = false}) {
    final w = large ? 90.0 : 64.0;
    final h = large ? 130.0 : 92.0;
    final col = _col(c.color);
    return Container(
      width: w, height: h,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [col, Color.lerp(col, Colors.black, 0.35)!]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white30, width: 1.5),
        boxShadow: [BoxShadow(color: col.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 5))],
      ),
      child: Center(child: Text('${c.value}', style: TextStyle(color: c.color == DosColor.jaune ? Colors.black : Colors.white, fontSize: large ? 36 : 24, fontWeight: FontWeight.w900))),
    );
  }
}

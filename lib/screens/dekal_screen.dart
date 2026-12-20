import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Dekal — jeu de cartes numériques simplifié (enchaîner des valeurs).
class DekalScreen extends StatefulWidget {
  const DekalScreen({super.key});
  @override
  State<DekalScreen> createState() => _DekalScreenState();
}

class _DekalScreenState extends State<DekalScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<int> deck;
  late List<int> hand;
  int top = 5;
  int score = 0;
  String status = 'Joue une carte ±1 ou égale';

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    deck = List.generate(40, (i) => (i % 10) + 1)..shuffle(_random);
    hand = [];
    for (var i = 0; i < 7; i++) hand.add(deck.removeLast());
    top = deck.removeLast();
    score = 0;
    status = 'Joue une carte proche de $top';
    setState(() {});
  }

  void _play(int i) {
    final c = hand[i];
    if ((c - top).abs() > 1 && c != top) return;
    setState(() {
      hand.removeAt(i);
      top = c;
      score++;
      if (deck.isNotEmpty) hand.add(deck.removeLast());
      status = hand.isEmpty ? 'Gagné ! Score $score' : 'OK — dessus: $top';
    });
  }

  void _draw() {
    if (deck.isEmpty) return;
    setState(() {
      hand.add(deck.removeLast());
      status = 'Pioché';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('DEKAL', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(padding: const EdgeInsets.all(12), child: Text(status, style: const TextStyle(color: Colors.white70))),
            const Spacer(),
            Container(
              width: 90,
              height: 120,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF5C6BC0), Color(0xFF283593)]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white30),
                boxShadow: [BoxShadow(color: Colors.indigo.withOpacity(0.4), blurRadius: 12)],
              ),
              child: Center(child: Text('$top', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900))),
            ),
            const Spacer(),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: hand.length,
                itemBuilder: (_, i) {
                  final c = hand[i];
                  final can = (c - top).abs() <= 1 || c == top;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: can ? () => _play(i) : null,
                      child: Opacity(
                        opacity: can ? 1 : 0.4,
                        child: Container(
                          width: 64,
                          height: 96,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0xFF26A69A), Color(0xFF00695C)]),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: can ? _gold : Colors.white24, width: can ? 2 : 1),
                          ),
                          child: Center(child: Text('$c', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900))),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton(
                onPressed: _draw,
                style: OutlinedButton.styleFrom(foregroundColor: _gold, side: BorderSide(color: _gold)),
                child: const Text('PIOCHER'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

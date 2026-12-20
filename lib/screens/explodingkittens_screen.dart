import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ExplodingKittensScreen extends StatefulWidget {
  const ExplodingKittensScreen({super.key});
  @override
  State<ExplodingKittensScreen> createState() => _ExplodingKittensScreenState();
}

class _ExplodingKittensScreenState extends State<ExplodingKittensScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _names = ['Chat explosif', 'Dégonfle', 'Attaque', 'Passe', 'Favori', 'Non', 'Mélange'];
  late List<int> deck;
  late List<int> hand;
  bool alive = true;
  String status = 'Pioche… évite le chat ou dégonfle';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    deck = [0];
    for (var i = 1; i < 7; i++) for (var j = 0; j < 3; j++) deck.add(i);
    deck.shuffle(_random);
    hand = [1];
    for (var i = 0; i < 4; i++) if (deck.isNotEmpty) hand.add(deck.removeLast());
    alive = true;
    status = 'Joue une carte ou pioche';
    setState(() {});
  }

  void _draw() {
    if (!alive || deck.isEmpty) return;
    final c = deck.removeLast();
    setState(() {
      if (c == 0) {
        if (hand.contains(1)) {
          hand.remove(1);
          deck.insert(_random.nextInt(deck.length + 1), 0);
          status = 'Chat explosif ! Dégonflé';
        } else {
          alive = false;
          status = 'BOOM — perdu';
        }
      } else {
        hand.add(c);
        status = 'Pioché: ${_names[c]}';
      }
    });
  }

  void _play(int i) {
    if (!alive) return;
    final c = hand[i];
    if (c == 0 || c == 1) return;
    setState(() {
      hand.removeAt(i);
      if (c == 6) { deck.shuffle(_random); status = 'Mélange'; }
      else status = 'Joué: ${_names[c]}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('EXPLODING KITTENS', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 14)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text(status, style: TextStyle(color: Colors.white70))),
        Text('Pioche: ${deck.length}', style: TextStyle(color: _gold)),
        Spacer(),
        SizedBox(height: 120, child: ListView.builder(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12),
          itemCount: hand.length, itemBuilder: (_, i) {
            final c = hand[i];
            return Padding(padding: EdgeInsets.only(right: 8), child: GestureDetector(onTap: () => _play(i), child: Container(
              width: 90, height: 110,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFFF8A65), Color(0xFFD84315)]), borderRadius: BorderRadius.circular(12)),
              child: Center(child: Text(_names[c], textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
            )));
          })),
        Padding(padding: EdgeInsets.all(16), child: FilledButton(onPressed: alive ? _draw : null, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: Size(double.infinity, 48)), child: Text('PIOCHER'))),
      ])),
    );
  }
}

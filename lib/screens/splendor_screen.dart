import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Splendor simplifié — gemmes, cartes bonus, points.
class SplendorScreen extends StatefulWidget {
  const SplendorScreen({super.key});
  @override
  State<SplendorScreen> createState() => _SplendorScreenState();
}

class _SplendorScreenState extends State<SplendorScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _gemColors = [Color(0xFFE53935), Color(0xFF1E88E5), Color(0xFF43A047), Color(0xFF8E24AA), Color(0xFF212121)];
  late List<int> gems; // player gems 5 colors
  late List<int> bonuses;
  late List<List<int>> cards; // [cost0..4, points, bonusColor]
  int points = 0;
  String status = 'Prends 3 gemmes ou achète une carte';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    gems = List.filled(5, 0);
    bonuses = List.filled(5, 0);
    cards = List.generate(6, (_) => [
      _random.nextInt(3), _random.nextInt(3), _random.nextInt(2), _random.nextInt(2), _random.nextInt(2),
      1 + _random.nextInt(3), _random.nextInt(5),
    ]);
    points = 0;
    status = 'Collecte des gemmes et achète des cartes';
    setState(() {});
  }

  void _takeGem(int c) {
    setState(() { gems[c]++; status = 'Gemme prise'; });
  }

  void _buy(int i) {
    final card = cards[i];
    for (var c = 0; c < 5; c++) {
      final need = card[c] - bonuses[c];
      if (need > 0 && gems[c] < need) {
        setState(() => status = 'Pas assez de gemmes');
        return;
      }
    }
    setState(() {
      for (var c = 0; c < 5; c++) {
        final need = card[c] - bonuses[c];
        if (need > 0) gems[c] -= need;
      }
      bonuses[card[6]]++;
      points += card[5];
      cards[i] = [
        _random.nextInt(3), _random.nextInt(3), _random.nextInt(2), _random.nextInt(2), _random.nextInt(2),
        1 + _random.nextInt(3), _random.nextInt(5),
      ];
      status = 'Carte achetée ! Points: $points';
      if (points >= 15) status = 'Victoire ! $points points';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('SPLENDOR', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(10), child: Text('$status — $points pts', style: TextStyle(color: Colors.white70, fontSize: 13))),
        // Gems
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (c) => GestureDetector(
          onTap: () => _takeGem(c),
          child: Container(width: 44, height: 44, margin: EdgeInsets.all(4),
            decoration: BoxDecoration(color: _gemColors[c], shape: BoxShape.circle, border: Border.all(color: Colors.white24),
              boxShadow: [BoxShadow(color: _gemColors[c].withOpacity(0.4), blurRadius: 8)]),
            child: Center(child: Text('${gems[c]}', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
        ))),
        Text('Bonus: ${bonuses.join(" ")}', style: TextStyle(color: Colors.white38, fontSize: 11)),
        SizedBox(height: 12),
        Expanded(child: ListView.builder(padding: EdgeInsets.symmetric(horizontal: 12), itemCount: cards.length, itemBuilder: (_, i) {
          final card = cards[i];
          return GestureDetector(
            onTap: () => _buy(i),
            child: Container(
              margin: EdgeInsets.only(bottom: 8), padding: EdgeInsets.all(12),
              decoration: BoxDecoration(color: Color(0xFF151B28), borderRadius: BorderRadius.circular(12), border: Border.all(color: _gemColors[card[6]].withOpacity(0.5))),
              child: Row(children: [
                Container(width: 12, height: 40, decoration: BoxDecoration(color: _gemColors[card[6]], borderRadius: BorderRadius.circular(4))),
                SizedBox(width: 12),
                Expanded(child: Text('Coût: ${card.sublist(0,5).join(" ")}  |  ${card[5]} pts', style: TextStyle(color: Colors.white70, fontSize: 13))),
                Icon(Icons.shopping_cart, color: _gold, size: 20),
              ]),
            ),
          );
        })),
      ])),
    );
  }
}

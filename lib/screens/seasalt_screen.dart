import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SeaSaltScreen extends StatefulWidget {
  const SeaSaltScreen({super.key});
  @override
  State<SeaSaltScreen> createState() => _SeaSaltScreenState();
}

class _SeaSaltScreenState extends State<SeaSaltScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final names = ['Crabe', 'Bateau', 'Poisson', 'Coquillage', 'Poulpe', 'Vague'];
  final colors = [Color(0xFFE57373), Color(0xFF64B5F6), Color(0xFF81C784), Color(0xFFFFD54F), Color(0xFFBA68C8), Color(0xFF4DD0E1)];
  late List<int> hand;
  late List<int> duo;
  int score = 0;
  String status = 'Constitue des duos ou combos';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    hand = List.generate(7, (_) => _random.nextInt(6));
    duo = [];
    score = 0;
    status = 'Tap une carte pour la garder en duo';
    setState(() {});
  }

  void _pick(int i) {
    setState(() {
      duo.add(hand.removeAt(i));
      if (duo.length >= 2) {
        if (duo[duo.length-1] == duo[duo.length-2]) {
          score += 3;
          status = 'Duo ! +3 (score $score)';
        } else {
          score += 1;
          status = 'Combo +1 (score $score)';
        }
      }
      if (hand.isEmpty) {
        hand = List.generate(5, (_) => _random.nextInt(6));
        status = 'Nouvelle main — Score $score';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('SEA SALT & PAPER', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 14)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text('$status', style: TextStyle(color: Colors.white70))),
        if (duo.isNotEmpty) Wrap(spacing: 6, children: duo.map((c) => Chip(label: Text(names[c]), backgroundColor: colors[c])).toList()),
        Expanded(child: GridView.builder(
          padding: EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.75),
          itemCount: hand.length,
          itemBuilder: (_, i) {
            final c = hand[i];
            return GestureDetector(onTap: () => _pick(i), child: Container(
              decoration: BoxDecoration(gradient: LinearGradient(colors: [colors[c], Color.lerp(colors[c], Colors.black, 0.3)!]), borderRadius: BorderRadius.circular(12)),
              child: Center(child: Text(names[c], textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
            ));
          },
        )),
      ])),
    );
  }
}

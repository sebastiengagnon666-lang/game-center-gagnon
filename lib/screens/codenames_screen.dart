import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Codenames simplifié solo — grille 5x5, trouve les agents d'une équipe via indices auto.
class CodenamesScreen extends StatefulWidget {
  const CodenamesScreen({super.key});
  @override
  State<CodenamesScreen> createState() => _CodenamesScreenState();
}

class _CodenamesScreenState extends State<CodenamesScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  static const _words = [
    'Lune','Bateau','Chat','Forêt','Robot','Épée','Pomme','Train','Glace','Livre',
    'Dragon','Café','Montagne','Clé','Oiseau','Pont','Feu','Couronne','Mur','Soleil',
    'Poisson','Tour','Nuit','Rose','Vent','Château','Lion','Étoile','Rivière','Masque',
  ];
  late List<String> grid;
  late List<int> types; // 0 neutral, 1 red, 2 blue, 3 assassin
  late List<bool> revealed;
  int redLeft = 9, blueLeft = 8;
  bool playerRed = true;
  String status = 'Équipe rouge — trouve les agents rouges';
  bool over = false;

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    final w = List<String>.from(_words)..shuffle(_random);
    grid = w.take(25).toList();
    types = List.filled(25, 0);
    final idx = List.generate(25, (i) => i)..shuffle(_random);
    for (var i = 0; i < 9; i++) types[idx[i]] = 1;
    for (var i = 9; i < 17; i++) types[idx[i]] = 2;
    types[idx[17]] = 3;
    revealed = List.filled(25, false);
    redLeft = 9; blueLeft = 8;
    playerRed = true; over = false;
    status = 'Équipe rouge — tape une carte';
    setState(() {});
  }

  void _tap(int i) {
    if (over || revealed[i]) return;
    setState(() {
      revealed[i] = true;
      final t = types[i];
      if (t == 3) { over = true; status = 'Assassin ! Perdu'; return; }
      if (t == 1) { redLeft--; status = 'Rouge !'; }
      else if (t == 2) { blueLeft--; status = 'Bleu…'; }
      else { status = 'Neutre'; }
      if (redLeft == 0) { over = true; status = 'Rouge gagne !'; }
      if (blueLeft == 0) { over = true; status = 'Bleu gagne !'; }
    });
  }

  Color _color(int i) {
    if (!revealed[i]) return const Color(0xFF2A2A20);
    switch (types[i]) {
      case 1: return const Color(0xFFC62828);
      case 2: return const Color(0xFF1565C0);
      case 3: return const Color(0xFF212121);
      default: return const Color(0xFF6D4C41);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(title: Text('CODENAMES', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 16)), backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.all(10), child: Text('$status  R:$redLeft B:$blueLeft', style: const TextStyle(color: Colors.white70, fontSize: 13))),
        Expanded(child: GridView.builder(
          padding: const EdgeInsets.all(10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, crossAxisSpacing: 6, mainAxisSpacing: 6, childAspectRatio: 0.85),
          itemCount: 25,
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => _tap(i),
            child: Container(
              decoration: BoxDecoration(color: _color(i), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white12),
                boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(1, 2))]),
              child: Center(child: Text(grid[i], textAlign: TextAlign.center, style: TextStyle(color: revealed[i] ? Colors.white : _gold, fontSize: 11, fontWeight: FontWeight.bold))),
            ),
          ),
        )),
      ])),
    );
  }
}

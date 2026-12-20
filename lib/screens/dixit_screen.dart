import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DixitScreen extends StatefulWidget {
  const DixitScreen({super.key});
  @override
  State<DixitScreen> createState() => _DixitScreenState();
}

class _DixitScreenState extends State<DixitScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _themes = ['Rêve', 'Voyage', 'Mystère', 'Enfance', 'Nuit', 'Forêt', 'Océan', 'Masque', 'Étoile', 'Château'];
  late List<int> hand;
  late String clue;
  int score = 0;
  int? storyteller;
  String status = 'Choisis la carte de l’indice';

  @override
  void initState() { super.initState(); _newRound(); }

  void _newRound() {
    hand = List.generate(5, (_) => _random.nextInt(_themes.length));
    storyteller = _random.nextInt(5);
    clue = 'Indice: « ${_themes[hand[storyteller!]]}… »';
    status = 'Quelle carte correspond ?';
    setState(() {});
  }

  void _pick(int i) {
    setState(() {
      if (i == storyteller) { score += 3; status = 'Bien vu ! +3 (total $score)'; }
      else status = 'Raté — c’était la carte ${storyteller! + 1}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('DIXIT', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: () { score = 0; _newRound(); })]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(16), child: Text(clue, style: TextStyle(color: _gold, fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
        Text(status, style: TextStyle(color: Colors.white70)),
        Expanded(child: GridView.builder(
          padding: EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.75),
          itemCount: hand.length,
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => _pick(i),
            child: Container(
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)]), borderRadius: BorderRadius.circular(16)),
              child: Center(child: Text(_themes[hand[i]], style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            ),
          ),
        )),
        Padding(padding: EdgeInsets.all(12), child: FilledButton(onPressed: _newRound, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: Size(double.infinity, 44)), child: Text('MANCHE SUIVANTE'))),
      ])),
    );
  }
}

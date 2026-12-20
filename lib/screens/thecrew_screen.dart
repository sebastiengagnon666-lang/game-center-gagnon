import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TheCrewScreen extends StatefulWidget {
  const TheCrewScreen({super.key});
  @override
  State<TheCrewScreen> createState() => _TheCrewScreenState();
}

class _TheCrewScreenState extends State<TheCrewScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<List<int>> hand; // [value, color]
  late List<List<int>> mission; // cards to win
  int tricks = 0;
  int won = 0;
  String status = 'Remporte les cartes mission en plis';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    final deck = <List<int>>[];
    for (var c = 0; c < 4; c++) for (var v = 1; v <= 9; v++) deck.add([v, c]);
    deck.shuffle(_random);
    hand = deck.take(5).toList();
    mission = deck.skip(5).take(2).toList();
    tricks = 0; won = 0;
    status = 'Joue une carte pour le pli';
    setState(() {});
  }

  Color _col(int c) => [Color(0xFFE53935), Color(0xFF1E88E5), Color(0xFF43A047), Color(0xFFFDD835)][c];

  void _play(int i) {
    setState(() {
      final card = hand.removeAt(i);
      tricks++;
      // simplified: higher value wins mission match
      for (var m = 0; m < mission.length; m++) {
        if (mission[m][0] == card[0] && mission[m][1] == card[1]) {
          won++;
          mission.removeAt(m);
          status = 'Mission réussie ! ($won)';
          break;
        }
      }
      if (mission.isEmpty) status = 'Toutes les missions OK !';
      else if (hand.isEmpty) status = won > 0 ? 'Fin — $won missions' : 'Échec des missions';
      else status = 'Pli $tricks — continue';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('THE CREW', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text(status, style: TextStyle(color: Colors.white70))),
        Text('Missions', style: TextStyle(color: _gold)),
        Wrap(spacing: 8, children: mission.map((m) => Container(
          width: 48, height: 64, decoration: BoxDecoration(color: _col(m[1]), borderRadius: BorderRadius.circular(8)),
          child: Center(child: Text('${m[0]}', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
        )).toList()),
        Spacer(),
        SizedBox(height: 110, child: ListView.builder(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12),
          itemCount: hand.length, itemBuilder: (_, i) {
            final c = hand[i];
            return Padding(padding: EdgeInsets.only(right: 8), child: GestureDetector(onTap: () => _play(i), child: Container(
              width: 64, height: 96,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [_col(c[1]), Color.lerp(_col(c[1]), Colors.black, 0.4)!]), borderRadius: BorderRadius.circular(12)),
              child: Center(child: Text('${c[0]}', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900))),
            )));
          })),
        SizedBox(height: 16),
      ])),
    );
  }
}

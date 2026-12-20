import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SmallWorldScreen extends StatefulWidget {
  const SmallWorldScreen({super.key});
  @override
  State<SmallWorldScreen> createState() => _SmallWorldScreenState();
}

class _SmallWorldScreenState extends State<SmallWorldScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final races = ['Humains', 'Nains', 'Elfes', 'Orcs', 'Mages', 'Skeletons'];
  late List<int> regions; // owner 0 player, 1 ai, -1 empty
  late String race;
  int tokens = 8;
  int score = 0;
  int turn = 1;
  String status = 'Conquiers des régions';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    regions = List.filled(10, -1);
    race = races[_random.nextInt(races.length)];
    tokens = 8; score = 0; turn = 1;
    status = 'Race: $race — conquiers';
    setState(() {});
  }

  void _conquer(int i) {
    if (tokens < 1) return;
    setState(() {
      final cost = regions[i] == -1 ? 1 : 2;
      if (tokens < cost) { status = 'Pas assez de jetons'; return; }
      tokens -= cost;
      regions[i] = 0;
      score++;
      status = 'Région ${i+1} conquise — Score $score';
      // AI
      final aiTargets = List.generate(10, (j) => j).where((j) => regions[j] != 0).toList();
      if (aiTargets.isNotEmpty) {
        final t = aiTargets[_random.nextInt(aiTargets.length)];
        regions[t] = 1;
      }
      turn++;
      if (turn > 8) status = 'Fin — Score $score ($race)';
    });
  }

  void _decline() {
    setState(() {
      race = races[_random.nextInt(races.length)];
      tokens = 6;
      status = 'Déclin → nouvelle race: $race';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('SMALL WORLD', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text('$status — Jetons $tokens — Tour $turn/8', style: TextStyle(color: Colors.white70, fontSize: 13))),
        Expanded(child: GridView.builder(
          padding: EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, crossAxisSpacing: 8, mainAxisSpacing: 8),
          itemCount: 10,
          itemBuilder: (_, i) {
            Color col = Color(0xFF1A2030);
            if (regions[i] == 0) col = Color(0xFF1565C0);
            if (regions[i] == 1) col = Color(0xFFC62828);
            return GestureDetector(onTap: turn <= 8 ? () => _conquer(i) : null, child: Container(
              decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12)),
              child: Center(child: Text('${i+1}', style: TextStyle(color: Colors.white70))),
            ));
          },
        )),
        Padding(padding: EdgeInsets.all(12), child: OutlinedButton(onPressed: _decline, style: OutlinedButton.styleFrom(foregroundColor: _gold, minimumSize: Size(double.infinity, 44)), child: Text('DÉCLIN (changer de race)'))),
      ])),
    );
  }
}

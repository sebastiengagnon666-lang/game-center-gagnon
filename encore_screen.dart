import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Encore! / Noch mal! simplifié — griller cases par couleur avec dés.
class EncoreScreen extends StatefulWidget {
  const EncoreScreen({super.key});
  @override
  State<EncoreScreen> createState() => _EncoreScreenState();
}

class _EncoreScreenState extends State<EncoreScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _rowColors = [Color(0xFFE53935), Color(0xFFFDD835), Color(0xFF43A047), Color(0xFF1E88E5)];
  late List<List<bool>> filled; // 4 rows x 11
  int diceColor = 0, diceNum = 1;
  int score = 0;
  String status = 'Lance les dés';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    filled = List.generate(4, (_) => List.filled(11, false));
    score = 0;
    status = 'Lance les dés';
    setState(() {});
  }

  void _roll() {
    setState(() {
      diceColor = _random.nextInt(4);
      diceNum = 1 + _random.nextInt(6);
      status = "Coche une case ${['Rouge', 'Jaune', 'Vert', 'Bleu'][diceColor]} ≤ $diceNum";
    });
  }

  void _mark(int row, int col) {
    if (row != diceColor || filled[row][col]) return;
    // must be sequential from left
    for (var i = 0; i < col; i++) if (!filled[row][i]) return;
    setState(() {
      filled[row][col] = true;
      score++;
      if (filled[row].every((v) => v)) score += 5;
      status = 'Score $score — relance';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('ENCORE !', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text(status, style: TextStyle(color: Colors.white70))),
        FilledButton(onPressed: _roll, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black), child: Text('LANCER')),
        SizedBox(height: 12),
        ...List.generate(4, (r) => Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(children: [
            Container(width: 16, height: 28, decoration: BoxDecoration(color: _rowColors[r], borderRadius: BorderRadius.circular(4))),
            SizedBox(width: 6),
            ...List.generate(11, (c) => Expanded(child: GestureDetector(
              onTap: () => _mark(r, c),
              child: Container(
                height: 28, margin: EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  color: filled[r][c] ? _rowColors[r] : Color(0xFF1A2030),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.white12),
                ),
                child: Center(child: Text('${c+2}', style: TextStyle(color: filled[r][c] ? Colors.white : Colors.white38, fontSize: 9))),
              ),
            ))),
          ]),
        )),
        SizedBox(height: 20),
        Text('Score: $score', style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.bold)),
      ])),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Très Futé ! simplifié — dés et grilles de score.
class TresFuteScreen extends StatefulWidget {
  const TresFuteScreen({super.key});
  @override
  State<TresFuteScreen> createState() => _TresFuteScreenState();
}

class _TresFuteScreenState extends State<TresFuteScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _colors = [Color(0xFFE53935), Color(0xFFFDD835), Color(0xFF43A047), Color(0xFF1E88E5), Color(0xFF8E24AA)];
  late List<int> dice;
  late List<List<bool>> rows;
  int score = 0;
  String status = 'Lance et coche';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    dice = List.generate(5, (_) => 1);
    rows = List.generate(5, (_) => List.filled(10, false));
    score = 0;
    status = 'Lance les dés';
    setState(() {});
  }

  void _roll() {
    setState(() {
      dice = List.generate(5, (_) => 1 + _random.nextInt(6));
      status = 'Coche une case correspondant à un dé';
    });
  }

  void _mark(int row, int col) {
    if (rows[row][col]) return;
    final need = col + 1;
    if (!dice.contains(need) && !dice.contains(need > 6 ? need - 6 : need)) return;
    setState(() {
      rows[row][col] = true;
      score++;
      if (rows[row].every((v) => v)) score += 10;
      status = 'Score $score';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('TRÈS FUTÉ !', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 16)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(10), child: Text('$status — $score pts', style: TextStyle(color: Colors.white70))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: dice.map((d) => Container(
          width: 40, height: 40, margin: EdgeInsets.all(4),
          decoration: BoxDecoration(color: Color(0xFF2A2A3A), borderRadius: BorderRadius.circular(8), border: Border.all(color: _gold.withOpacity(0.5))),
          child: Center(child: Text('$d', style: TextStyle(color: _gold, fontWeight: FontWeight.bold, fontSize: 18))),
        )).toList()),
        FilledButton(onPressed: _roll, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black), child: Text('LANCER')),
        SizedBox(height: 12),
        ...List.generate(5, (r) => Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Row(children: [
            Container(width: 12, height: 24, color: _colors[r]),
            SizedBox(width: 4),
            ...List.generate(10, (c) => Expanded(child: GestureDetector(
              onTap: () => _mark(r, c),
              child: Container(height: 24, margin: EdgeInsets.only(right: 2),
                decoration: BoxDecoration(color: rows[r][c] ? _colors[r] : Color(0xFF1A2030), borderRadius: BorderRadius.circular(3)),
                child: Center(child: Text('${c+1}', style: TextStyle(color: Colors.white38, fontSize: 8)))),
            ))),
          ]),
        )),
      ])),
    );
  }
}

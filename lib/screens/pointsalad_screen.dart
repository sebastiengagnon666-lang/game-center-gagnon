import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PointSaladScreen extends StatefulWidget {
  const PointSaladScreen({super.key});
  @override
  State<PointSaladScreen> createState() => _PointSaladScreenState();
}

class _PointSaladScreenState extends State<PointSaladScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _veg = ['🥕','🥦','🌽','🍅','🥬','🌶️'];
  final _colors = [Color(0xFFFF8A65), Color(0xFF66BB6A), Color(0xFFFFCA28), Color(0xFFEF5350), Color(0xFF9CCC65), Color(0xFFE53935)];
  late List<int> market; // 6 cards as veg indices
  late List<int> hand;
  int score = 0;
  String status = 'Prends un légume ou une carte point';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    market = List.generate(6, (_) => _random.nextInt(6));
    hand = [];
    score = 0;
    status = 'Collecte des légumes';
    setState(() {});
  }

  void _take(int i) {
    setState(() {
      hand.add(market[i]);
      market[i] = _random.nextInt(6);
      // score: pairs
      final counts = List.filled(6, 0);
      for (final v in hand) counts[v]++;
      score = counts.fold(0, (s, c) => s + (c ~/ 2) * 2 + (c ~/ 3) * 3);
      status = 'Score: $score';
      if (hand.length >= 12) status = 'Fin ! Score $score';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('POINT SALAD', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 16)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text('$status', style: TextStyle(color: Colors.white70))),
        Wrap(spacing: 8, runSpacing: 8, children: List.generate(6, (i) => GestureDetector(
          onTap: () => _take(i),
          child: Container(width: 70, height: 90, decoration: BoxDecoration(color: _colors[market[i]], borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: _colors[market[i]].withOpacity(0.4), blurRadius: 8)]),
            child: Center(child: Text(_veg[market[i]], style: TextStyle(fontSize: 32)))),
        ))),
        SizedBox(height: 20),
        Text('Main (${hand.length})', style: TextStyle(color: _gold)),
        Wrap(spacing: 4, children: hand.map((v) => Text(_veg[v], style: TextStyle(fontSize: 24))).toList()),
      ])),
    );
  }
}

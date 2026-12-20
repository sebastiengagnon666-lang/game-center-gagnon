import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Kingdomino simplifié — placer des dominos terrain, score par zones.
class KingdominoScreen extends StatefulWidget {
  const KingdominoScreen({super.key});
  @override
  State<KingdominoScreen> createState() => _KingdominoScreenState();
}

class _KingdominoScreenState extends State<KingdominoScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  // terrain types 0-5
  final _terrainColors = [
    Color(0xFF66BB6A), // pré
    Color(0xFF42A5F5), // eau
    Color(0xFFFFCA28), // champ
    Color(0xFF8D6E63), // forêt
    Color(0xFF78909C), // mine
    Color(0xFFEF5350), // montagne
  ];
  late List<List<int?>> board; // 5x5, null empty, -1 castle
  late List<List<int>> current; // domino [t1, crowns1, t2, crowns2]
  int score = 0;
  String status = 'Place le domino adjacent au château ou terrain';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    board = List.generate(5, (_) => List.filled(5, null));
    board[2][2] = -1; // castle
    current = _drawDomino();
    score = 0;
    status = 'Place le domino';
    setState(() {});
  }

  List<int> _drawDomino() {
    return [_random.nextInt(6), _random.nextInt(2), _random.nextInt(6), _random.nextInt(2)];
  }

  void _place(int r, int c, bool horizontal) {
    final r2 = horizontal ? r : r + 1;
    final c2 = horizontal ? c + 1 : c;
    if (r2 > 4 || c2 > 4) return;
    if (board[r][c] != null || board[r2][c2] != null) return;
    // must touch existing
    bool touch = _touches(r, c) || _touches(r2, c2);
    if (!touch) return;
    setState(() {
      board[r][c] = current[0];
      board[r2][c2] = current[2];
      current = _drawDomino();
      score = _calcScore();
      status = 'Score: $score';
    });
  }

  bool _touches(int r, int c) {
    for (final d in [[0,1],[0,-1],[1,0],[-1,0]]) {
      final nr = r + d[0], nc = c + d[1];
      if (nr >= 0 && nr < 5 && nc >= 0 && nc < 5 && board[nr][nc] != null) return true;
    }
    return false;
  }

  int _calcScore() {
    // simplified: count cells * (1+crowns estimate)
    var s = 0;
    for (var r = 0; r < 5; r++)
      for (var c = 0; c < 5; c++)
        if (board[r][c] != null && board[r][c]! >= 0) s += 1;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('KINGDOMINO', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text('$status', style: TextStyle(color: Colors.white70))),
        // current domino
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 40, height: 40, color: _terrainColors[current[0]], margin: EdgeInsets.all(2)),
          Container(width: 40, height: 40, color: _terrainColors[current[2]], margin: EdgeInsets.all(2)),
          SizedBox(width: 12),
          Text('Domino actuel', style: TextStyle(color: _gold, fontSize: 12)),
        ]),
        Expanded(child: Center(child: AspectRatio(aspectRatio: 1, child: GridView.builder(
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, crossAxisSpacing: 3, mainAxisSpacing: 3),
          itemCount: 25,
          itemBuilder: (_, i) {
            final r = i ~/ 5, c = i % 5;
            final v = board[r][c];
            Color col = Color(0xFF1A2030);
            if (v == -1) col = _gold;
            else if (v != null) col = _terrainColors[v];
            return GestureDetector(
              onTap: () => _place(r, c, true),
              onLongPress: () => _place(r, c, false),
              child: Container(decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.white12))),
            );
          },
        )))),
        Text('Tap = horizontal • Appui long = vertical', style: TextStyle(color: Colors.white38, fontSize: 11)),
        SizedBox(height: 12),
      ])),
    );
  }
}

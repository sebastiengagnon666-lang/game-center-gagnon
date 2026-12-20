import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Blokus simplifié — place des pièces polyomino, un joueur.
class BlokusScreen extends StatefulWidget {
  const BlokusScreen({super.key});
  @override
  State<BlokusScreen> createState() => _BlokusScreenState();
}

class _BlokusScreenState extends State<BlokusScreen> {
  static const _gold = Color(0xFFFFD783);
  late List<List<int>> board; // 0 empty, 1 placed
  int piece = 0;
  final pieces = [
    [[0,0],[0,1]], // 2
    [[0,0],[0,1],[0,2]], // 3
    [[0,0],[0,1],[1,0],[1,1]], // square
    [[0,0],[1,0],[2,0],[2,1]], // L
    [[0,1],[1,0],[1,1],[1,2]], // T
  ];
  String status = 'Place une pièce (coin en coin)';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    board = List.generate(10, (_) => List.filled(10, 0));
    board[0][0] = 1; // start corner
    piece = 0;
    status = 'Place les pièces';
    setState(() {});
  }

  void _place(int r, int c) {
    final p = pieces[piece];
    // check fits
    for (final d in p) {
      final nr = r + d[0], nc = c + d[1];
      if (nr < 0 || nr >= 10 || nc < 0 || nc >= 10 || board[nr][nc] != 0) return;
    }
    setState(() {
      for (final d in p) board[r + d[0]][c + d[1]] = 1;
      piece = (piece + 1) % pieces.length;
      status = 'Pièce placée';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('BLOKUS', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(8), child: Text(status, style: TextStyle(color: Colors.white70))),
        Expanded(child: Center(child: AspectRatio(aspectRatio: 1, child: GridView.builder(
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 10),
          itemCount: 100,
          itemBuilder: (_, i) {
            final r = i ~/ 10, c = i % 10;
            return GestureDetector(
              onTap: () => _place(r, c),
              child: Container(
                margin: EdgeInsets.all(1),
                decoration: BoxDecoration(
                  color: board[r][c] == 1 ? Color(0xFF1E88E5) : Color(0xFF151B28),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          },
        )))),
      ])),
    );
  }
}

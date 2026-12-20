import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sequence simplifié — aligner 5 pions.
class SequenceScreen extends StatefulWidget {
  const SequenceScreen({super.key});
  @override
  State<SequenceScreen> createState() => _SequenceScreenState();
}

class _SequenceScreenState extends State<SequenceScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<List<int>> board; // 0 empty, 1 player, 2 ai
  late List<int> hand;
  String status = 'Place un pion (main = indices)';
  bool over = false;

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    board = List.generate(8, (_) => List.filled(8, 0));
    hand = List.generate(5, (_) => _random.nextInt(64));
    over = false;
    status = 'Tape une case pour jouer';
    setState(() {});
  }

  void _play(int r, int c) {
    if (over || board[r][c] != 0) return;
    setState(() {
      board[r][c] = 1;
      if (_checkWin(1)) { over = true; status = 'Tu gagnes !'; return; }
      // AI
      for (var i = 0; i < 20; i++) {
        final ar = _random.nextInt(8), ac = _random.nextInt(8);
        if (board[ar][ac] == 0) {
          board[ar][ac] = 2;
          if (_checkWin(2)) { over = true; status = 'L’IA gagne'; }
          break;
        }
      }
      if (!over) status = 'À toi';
    });
  }

  bool _checkWin(int p) {
    // horizontal / vertical / diag length 5
    for (var r = 0; r < 8; r++)
      for (var c = 0; c < 8; c++) {
        if (board[r][c] != p) continue;
        for (final d in [[0,1],[1,0],[1,1],[1,-1]]) {
          var n = 1;
          for (var k = 1; k < 5; k++) {
            final nr = r + d[0]*k, nc = c + d[1]*k;
            if (nr < 0 || nr >= 8 || nc < 0 || nc >= 8 || board[nr][nc] != p) break;
            n++;
          }
          if (n >= 5) return true;
        }
      }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('SEQUENCE', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(8), child: Text(status, style: TextStyle(color: Colors.white70))),
        Expanded(child: Center(child: AspectRatio(aspectRatio: 1, child: GridView.builder(
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: intCount(),
          itemCount: 64,
          itemBuilder: (_, i) {
            final r = i ~/ 8, c = i % 8;
            Color col = Color(0xFF1A2030);
            if (board[r][c] == 1) col = Color(0xFFE53935);
            if (board[r][c] == 2) col = Color(0xFF1E88E5);
            return GestureDetector(
              onTap: () => _play(r, c),
              child: Container(margin: EdgeInsets.all(2), decoration: BoxDecoration(color: col, shape: BoxShape.circle, border: Border.all(color: Colors.white12))),
            );
          },
        )))),
      ])),
    );
  }

  SliverGridDelegateWithFixedCrossAxisCount intCount() => SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8);
}

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tacta — jeu de tactique simplifié (placement + points).
class TactaScreen extends StatefulWidget {
  const TactaScreen({super.key});
  @override
  State<TactaScreen> createState() => _TactaScreenState();
}

class _TactaScreenState extends State<TactaScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<List<int>> board; // 0 empty, 1 player, 2 blocked
  int score = 0;
  int pieces = 8;
  String status = 'Place tes pions stratégiquement';

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    board = List.generate(6, (_) => List.filled(6, 0));
    // random blockers
    for (var i = 0; i < 5; i++) {
      board[_random.nextInt(6)][_random.nextInt(6)] = 2;
    }
    score = 0;
    pieces = 8;
    status = 'Place 8 pions — score par adjacence';
    setState(() {});
  }

  void _tap(int r, int c) {
    if (pieces <= 0 || board[r][c] != 0) return;
    setState(() {
      board[r][c] = 1;
      pieces--;
      // score neighbors
      var bonus = 0;
      for (final d in [[0,1],[0,-1],[1,0],[-1,0]]) {
        final nr = r + d[0], nc = c + d[1];
        if (nr >= 0 && nr < 6 && nc >= 0 && nc < 6 && board[nr][nc] == 1) bonus++;
      }
      score += 1 + bonus;
      status = pieces > 0 ? 'Pions restants: $pieces — Score $score' : 'Terminé ! Score $score';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('TACTA', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(padding: const EdgeInsets.all(12), child: Text(status, style: const TextStyle(color: Colors.white70))),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6),
                    itemCount: 36,
                    itemBuilder: (_, i) {
                      final r = i ~/ 6, c = i % 6;
                      Color col = const Color(0xFF1A2030);
                      if (board[r][c] == 1) col = _gold;
                      if (board[r][c] == 2) col = const Color(0xFF424242);
                      return GestureDetector(
                        onTap: () => _tap(r, c),
                        child: Container(
                          margin: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: col,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white12),
                            boxShadow: board[r][c] == 1
                                ? [BoxShadow(color: _gold.withOpacity(0.4), blurRadius: 8)]
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

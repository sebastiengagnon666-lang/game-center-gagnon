import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CarcassonneScreen extends StatefulWidget {
  const CarcassonneScreen({super.key});
  @override
  State<CarcassonneScreen> createState() => _CarcassonneScreenState();
}

class _CarcassonneScreenState extends State<CarcassonneScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<List<int>> grid;
  int score = 0;
  int meeples = 7;
  String status = 'Place des tuiles';

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    grid = List.generate(5, (_) => List.filled(5, -1));
    grid[2][2] = 0;
    score = 0;
    meeples = 7;
    status = 'Place une tuile adjacente';
    setState(() {});
  }

  void _place(int r, int c) {
    if (grid[r][c] != -1) return;
    bool touch = false;
    for (final d in [[0, 1], [0, -1], [1, 0], [-1, 0]]) {
      final nr = r + d[0];
      final nc = c + d[1];
      if (nr >= 0 && nr < 5 && nc >= 0 && nc < 5 && grid[nr][nc] != -1) touch = true;
    }
    if (!touch) return;
    setState(() {
      grid[r][c] = _random.nextInt(4);
      score += 1 + _random.nextInt(3);
      if (meeples > 0 && _random.nextBool()) {
        meeples--;
        score += 2;
      }
      status = 'Score $score — Meeples $meeples';
    });
  }

  Color _tileColor(int t) {
    const cols = [Color(0xFF66BB6A), Color(0xFF42A5F5), Color(0xFFFFCA28), Color(0xFF8D6E63)];
    return t < 0 ? const Color(0xFF1A2030) : cols[t];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('CARCASSONNE', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(status, style: const TextStyle(color: Colors.white70)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: 25,
                  itemBuilder: (context, i) {
                    final r = i ~/ 5;
                    final c = i % 5;
                    return GestureDetector(
                      onTap: () => _place(r, c),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _tileColor(grid[r][c]),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white12),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

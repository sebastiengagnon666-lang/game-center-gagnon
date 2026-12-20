import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RailroadInkScreen extends StatefulWidget {
  const RailroadInkScreen({super.key});
  @override
  State<RailroadInkScreen> createState() => _RailroadInkScreenState();
}

class _RailroadInkScreenState extends State<RailroadInkScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<List<int>> grid; // 0 empty, 1 road, 2 rail, 3 station
  int turn = 0;
  int score = 0;
  String status = 'Place routes et rails (7 tours)';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    grid = List.generate(6, (_) => List.filled(6, 0));
    turn = 0; score = 0;
    status = 'Tap: route · Long: rail · Double: station';
    setState(() {});
  }

  void _place(int r, int c, int type) {
    if (turn >= 7 || grid[r][c] != 0) return;
    setState(() {
      grid[r][c] = type;
      turn++;
      score = 0;
      for (final row in grid) for (final v in row) if (v != 0) score++;
      // connections bonus
      for (var i = 0; i < 6; i++) for (var j = 0; j < 5; j++) {
        if (grid[i][j] != 0 && grid[i][j+1] != 0) score++;
        if (grid[j][i] != 0 && grid[j+1][i] != 0) score++;
      }
      status = turn >= 7 ? 'Fin — Score $score' : 'Tour $turn/7 — Score $score';
    });
  }

  Color _c(int v) {
    if (v == 1) return const Color(0xFF546E7A);
    if (v == 2) return const Color(0xFF6D4C41);
    if (v == 3) return _gold;
    return const Color(0xFF1A2030);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(title: Text('RAILROAD INK', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Text(status, style: const TextStyle(color: Colors.white70))),
        Expanded(child: Center(child: AspectRatio(aspectRatio: 1, child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6),
          itemCount: 36,
          itemBuilder: (_, i) {
            final r = i ~/ 6, c = i % 6;
            return GestureDetector(
              onTap: () => _place(r, c, 1),
              onLongPress: () => _place(r, c, 2),
              onDoubleTap: () => _place(r, c, 3),
              child: Container(margin: const EdgeInsets.all(2), decoration: BoxDecoration(color: _c(grid[r][c]), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.white10))),
            );
          },
        )))),
        const Text('Tap = route · Long = rail · Double = gare', style: TextStyle(color: Colors.white38, fontSize: 12)),
        const SizedBox(height: 12),
      ])),
    );
  }
}

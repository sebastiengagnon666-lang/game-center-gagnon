import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LabyrintheScreen extends StatefulWidget {
  const LabyrintheScreen({super.key});
  @override
  State<LabyrintheScreen> createState() => _LabyrintheScreenState();
}

class _LabyrintheScreenState extends State<LabyrintheScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<List<int>> grid;
  int pr = 3, pc = 3;
  int treasures = 0;
  final target = 5;
  String status = 'Collecte les trésors dorés';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    grid = List.generate(7, (_) => List.generate(7, (_) => _random.nextDouble() < 0.22 ? 1 : 0));
    for (var i = 0; i < 7; i++) { grid[0][i]=0; grid[6][i]=0; grid[i][0]=0; grid[i][6]=0; }
    treasures = 0;
    var placed = 0;
    while (placed < target) {
      final r = _random.nextInt(7), c = _random.nextInt(7);
      if (grid[r][c] == 0 && !(r==3 && c==3)) { grid[r][c] = 2; placed++; }
    }
    pr = 3; pc = 3; grid[pr][pc] = 3;
    status = 'Trouve $target trésors';
    setState(() {});
  }

  void _move(int dr, int dc) {
    final nr = pr + dr, nc = pc + dc;
    if (nr < 0 || nr >= 7 || nc < 0 || nc >= 7 || grid[nr][nc] == 1) return;
    setState(() {
      grid[pr][pc] = 0;
      if (grid[nr][nc] == 2) { treasures++; status = 'Trésor $treasures/$target'; }
      pr = nr; pc = nc; grid[pr][pc] = 3;
      if (treasures >= target) status = 'Bravo ! Mission terminée';
    });
  }

  Color _color(int v) {
    if (v == 1) return const Color(0xFF3E2723);
    if (v == 2) return const Color(0xFFFFD700);
    if (v == 3) return const Color(0xFF1E88E5);
    return const Color(0xFF5D4037);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('LABYRINTHE', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Text('$status', style: const TextStyle(color: Colors.white70))),
        Expanded(child: Center(child: AspectRatio(aspectRatio: 1, child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
          itemCount: 49,
          itemBuilder: (_, i) {
            final r = i ~/ 7, c = i % 7;
            return GestureDetector(
              onTap: () { if ((r-pr).abs()+(c-pc).abs()==1) _move(r-pr, c-pc); },
              child: Container(margin: const EdgeInsets.all(2), decoration: BoxDecoration(color: _color(grid[r][c]), borderRadius: BorderRadius.circular(6))),
            );
          },
        )))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(onPressed: () => _move(-1, 0), icon: const Icon(Icons.arrow_upward, color: _gold, size: 32)),
          IconButton(onPressed: () => _move(1, 0), icon: const Icon(Icons.arrow_downward, color: _gold, size: 32)),
          IconButton(onPressed: () => _move(0, -1), icon: const Icon(Icons.arrow_back, color: _gold, size: 32)),
          IconButton(onPressed: () => _move(0, 1), icon: const Icon(Icons.arrow_forward, color: _gold, size: 32)),
        ]),
      ])),
    );
  }
}

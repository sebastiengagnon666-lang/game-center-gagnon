import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Ubongo simplifié — puzzle polyomino sur grille.
class UbongoScreen extends StatefulWidget {
  const UbongoScreen({super.key});
  @override
  State<UbongoScreen> createState() => _UbongoScreenState();
}

class _UbongoScreenState extends State<UbongoScreen> {
  static const _gold = Color(0xFFFFD783);
  late List<List<int>> grid; // 0 empty, 1 filled target, 2 placed
  int selected = 1;
  String status = 'Remplis la forme';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    grid = List.generate(5, (_) => List.filled(5, 0));
    // target shape
    for (final p in [[0,1],[0,2],[1,0],[1,1],[1,2],[2,1],[2,2],[3,2],[3,3]]) {
      grid[p[0]][p[1]] = 1;
    }
    selected = 1;
    status = 'Remplis toutes les cases sombres';
    setState(() {});
  }

  void _tap(int r, int c) {
    if (grid[r][c] == 0) return;
    setState(() {
      grid[r][c] = grid[r][c] == 1 ? 2 : 1;
      final done = grid.every((row) => row.every((v) => v != 1));
      if (done) status = 'Puzzle terminé !';
      else status = 'Continue…';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('UBONGO', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text(status, style: TextStyle(color: Colors.white70))),
        Expanded(child: Center(child: AspectRatio(aspectRatio: 1, child: GridView.builder(
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: intCount(),
          itemCount: 25,
          itemBuilder: (_, i) {
            final r = i ~/ 5, c = i % 5;
            Color col = Color(0xFF0F1420);
            if (grid[r][c] == 1) col = Color(0xFF2A3A4A);
            if (grid[r][c] == 2) col = _gold;
            return GestureDetector(
              onTap: () => _tap(r, c),
              child: Container(margin: EdgeInsets.all(2), decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.white10))),
            );
          },
        )))),
      ])),
    );
  }

  SliverGridDelegateWithFixedCrossAxisCount intCount() => SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5);
}

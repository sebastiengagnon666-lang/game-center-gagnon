import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Rush Hour simplifié — grille 6x6, sortir la voiture rouge.
class RushHourScreen extends StatefulWidget {
  const RushHourScreen({super.key});
  @override
  State<RushHourScreen> createState() => _RushHourScreenState();
}

class _RushHourScreenState extends State<RushHourScreen> {
  static const _gold = Color(0xFFFFD783);
  // 0 empty, 1 red car (horizontal 2), 2 vertical truck, 3 horizontal car
  late List<List<int>> grid;
  int moves = 0;
  String status = 'Sors la voiture rouge à droite';

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    grid = List.generate(6, (_) => List.filled(6, 0));
    // Red car at row 2, col 0-1
    grid[2][0] = 1; grid[2][1] = 1;
    // blockers
    grid[0][2] = 2; grid[1][2] = 2;
    grid[2][3] = 3; grid[2][4] = 3;
    grid[3][1] = 2; grid[4][1] = 2;
    grid[5][3] = 3; grid[5][4] = 3; grid[5][5] = 3;
    moves = 0;
    status = 'Sors la rouge par la droite';
    setState(() {});
  }

  void _tap(int r, int c) {
    final v = grid[r][c];
    if (v == 0) return;
    // try move right
    if (v == 1 || v == 3) {
      // find segment
      var c0 = c;
      while (c0 > 0 && grid[r][c0 - 1] == v) c0--;
      var len = 0;
      while (c0 + len < 6 && grid[r][c0 + len] == v) len++;
      if (c0 + len < 6 && grid[r][c0 + len] == 0) {
        setState(() {
          grid[r][c0] = 0;
          grid[r][c0 + len] = v;
          moves++;
          if (v == 1 && c0 + len == 5) status = 'Gagné en $moves coups !';
        });
      } else if (c0 > 0 && grid[r][c0 - 1] == 0) {
        setState(() {
          grid[r][c0 + len - 1] = 0;
          grid[r][c0 - 1] = v;
          moves++;
        });
      }
    } else if (v == 2) {
      var r0 = r;
      while (r0 > 0 && grid[r0 - 1][c] == v) r0--;
      var len = 0;
      while (r0 + len < 6 && grid[r0 + len][c] == v) len++;
      if (r0 + len < 6 && grid[r0 + len][c] == 0) {
        setState(() { grid[r0][c] = 0; grid[r0 + len][c] = v; moves++; });
      } else if (r0 > 0 && grid[r0 - 1][c] == 0) {
        setState(() { grid[r0 + len - 1][c] = 0; grid[r0 - 1][c] = v; moves++; });
      }
    }
  }

  Color _color(int v) {
    if (v == 1) return const Color(0xFFE53935);
    if (v == 2) return const Color(0xFF1E88E5);
    if (v == 3) return const Color(0xFF43A047);
    return const Color(0xFF1A2030);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('RUSH HOUR', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(padding: const EdgeInsets.all(12), child: Text('$status — Coups: $moves', style: const TextStyle(color: Colors.white70))),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(border: Border.all(color: _gold.withOpacity(0.5), width: 2), borderRadius: BorderRadius.circular(12)),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 6),
                      itemCount: 36,
                      itemBuilder: (_, i) {
                        final r = i ~/ 6, c = i % 6;
                        return GestureDetector(
                          onTap: () => _tap(r, c),
                          child: Container(
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(color: _color(grid[r][c]), borderRadius: BorderRadius.circular(6)),
                          ),
                        );
                      },
                    ),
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

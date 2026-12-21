import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LabyrintheScreen extends StatefulWidget {
  const LabyrintheScreen({super.key});
  @override
  State<LabyrintheScreen> createState() => _LabyrintheScreenState();
}

class _LabyrintheScreenState extends State<LabyrintheScreen> {
  static const _gold = Color(0xFFFFD783);
  late List<List<int>> grid;
  int pr = 0, pc = 0;
  String status = 'Trouve la sortie';

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    grid = List.generate(7, (_) => List.filled(7, 0));
    for (var i = 0; i < 12; i++) {
      grid[i % 7][(i * 3) % 7] = 1;
    }
    grid[6][6] = 2;
    pr = 0;
    pc = 0;
    status = 'Trouve la sortie';
    setState(() {});
  }

  void _move(int dr, int dc) {
    final nr = pr + dr;
    final nc = pc + dc;
    if (nr < 0 || nr > 6 || nc < 0 || nc > 6) return;
    if (grid[nr][nc] == 1) return;
    setState(() {
      pr = nr;
      pc = nc;
      if (grid[pr][pc] == 2) status = 'Sortie trouvee !';
      else status = 'Position ($pr,$pc)';
    });
  }

  Color _color(int v) {
    if (v == 1) return const Color(0xFF263238);
    if (v == 2) return const Color(0xFF66BB6A);
    return const Color(0xFF151B28);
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
                    crossAxisCount: 7,
                    crossAxisSpacing: 3,
                    mainAxisSpacing: 3,
                  ),
                  itemCount: 49,
                  itemBuilder: (context, i) {
                    final r = i ~/ 7;
                    final c = i % 7;
                    final isPlayer = r == pr && c == pc;
                    return Container(
                      decoration: BoxDecoration(
                        color: isPlayer ? _gold : _color(grid[r][c]),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    );
                  },
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: () => _move(-1, 0), icon: const Icon(Icons.arrow_upward, color: _gold, size: 32)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: () => _move(0, -1), icon: const Icon(Icons.arrow_back, color: _gold, size: 32)),
                const SizedBox(width: 24),
                IconButton(onPressed: () => _move(0, 1), icon: const Icon(Icons.arrow_forward, color: _gold, size: 32)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: () => _move(1, 0), icon: const Icon(Icons.arrow_downward, color: _gold, size: 32)),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

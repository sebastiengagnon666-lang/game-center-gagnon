import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RailroadScreen extends StatefulWidget {
  const RailroadScreen({super.key});
  @override
  State<RailroadScreen> createState() => _RailroadScreenState();
}

class _RailroadScreenState extends State<RailroadScreen> {
  static const _gold = Color(0xFFFFD783);
  late List<List<int>> grid;
  String status = 'Dessine ton reseau';

  @override
  void initState() {
    super.initState();
    grid = List.generate(7, (_) => List.filled(7, 0));
  }

  void _new() {
    setState(() {
      grid = List.generate(7, (_) => List.filled(7, 0));
      status = 'Dessine ton reseau';
    });
  }

  void _place(int r, int c, int v) {
    setState(() {
      grid[r][c] = v;
      status = 'Case ($r,$c) = $v';
    });
  }

  Color _c(int v) {
    if (v == 1) return const Color(0xFF78909C);
    if (v == 2) return const Color(0xFF42A5F5);
    if (v == 3) return _gold;
    return const Color(0xFF151B28);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('RAILROAD INK', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 14)),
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
                    return GestureDetector(
                      onTap: () => _place(r, c, 1),
                      onLongPress: () => _place(r, c, 2),
                      onDoubleTap: () => _place(r, c, 3),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _c(grid[r][c]),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white10),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text('Tap = route · Long = rail · Double = gare', style: TextStyle(color: Colors.white38, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

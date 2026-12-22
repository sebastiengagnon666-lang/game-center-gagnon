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
  String status = 'Joue';

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    grid = List.generate(7, (_) => List.generate(7, (_) => _random.nextInt(3)));
    status = 'Touche une case';
    setState(() {});
  }

  void _tap(int r, int c) {
    setState(() {
      grid[r][c] = (grid[r][c] + 1) % 3;
      status = 'Case ($r,$c)';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('LABYRINTHE', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 14)),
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
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: 49,
                  itemBuilder: (context, i) {
                    final r = i ~/ 7;
                    final c = i % 7;
                    final colors = [const Color(0xFF151B28), const Color(0xFF2A3A4A), _gold];
                    return GestureDetector(
                      onTap: () => _tap(r, c),
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors[grid[r][c] % 3],
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white10),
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

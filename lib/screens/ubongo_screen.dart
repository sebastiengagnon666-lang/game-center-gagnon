import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class UbongoScreen extends StatefulWidget {
  const UbongoScreen({super.key});
  @override
  State<UbongoScreen> createState() => _UbongoScreenState();
}

class _UbongoScreenState extends State<UbongoScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<List<int>> grid;
  String status = 'Remplis la grille';

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    grid = List.generate(5, (_) => List.generate(5, (_) => _random.nextBool() ? 1 : 0));
    status = 'Touche les cases';
    setState(() {});
  }

  void _tap(int r, int c) {
    setState(() {
      grid[r][c] = grid[r][c] == 2 ? 0 : 2;
      status = 'Cases: ${grid.expand((e) => e).where((v) => v == 2).length}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('UBONGO', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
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
                    Color col = const Color(0xFF0F1420);
                    if (grid[r][c] == 1) col = const Color(0xFF2A3A4A);
                    if (grid[r][c] == 2) col = _gold;
                    return GestureDetector(
                      onTap: () => _tap(r, c),
                      child: Container(
                        decoration: BoxDecoration(
                          color: col,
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

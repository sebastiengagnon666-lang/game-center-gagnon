import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Azul simplifié — prendre des tuiles d'une fabrique, remplir des lignes, scorer.
class AzulScreen extends StatefulWidget {
  const AzulScreen({super.key});
  @override
  State<AzulScreen> createState() => _AzulScreenState();
}

class _AzulScreenState extends State<AzulScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _colors = [Color(0xFF1E88E5), Color(0xFFE53935), Color(0xFF43A047), Color(0xFFFDD835), Color(0xFF8E24AA)];
  late List<List<int>> factories; // 5 factories x up to 4 tiles
  late List<List<int?>> pattern; // 5 rows, length row+1
  late List<List<bool>> wall; // 5x5
  int score = 0;
  String status = 'Choisis une fabrique puis une couleur';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    factories = List.generate(5, (_) => List.generate(4, (_) => _random.nextInt(5)));
    pattern = List.generate(5, (r) => List.filled(r + 1, null));
    wall = List.generate(5, (_) => List.filled(5, false));
    score = 0;
    status = 'Prends des tuiles d\'une fabrique';
    setState(() {});
  }

  void _take(int fi, int color) {
    final tiles = factories[fi].where((t) => t == color).toList();
    if (tiles.isEmpty) return;
    // place in first available pattern row that can accept
    for (var r = 0; r < 5; r++) {
      if (pattern[r].every((c) => c == null || c == color) && pattern[r].where((c) => c == null).isNotEmpty && !wall[r][color]) {
        setState(() {
          for (var i = 0; i < pattern[r].length && tiles.isNotEmpty; i++) {
            if (pattern[r][i] == null) { pattern[r][i] = tiles.removeLast(); }
          }
          factories[fi] = factories[fi].where((t) => t != color).toList();
          // fill row complete -> wall
          if (pattern[r].every((c) => c != null)) {
            wall[r][color] = true;
            score += 1;
            pattern[r] = List.filled(r + 1, null);
            status = 'Ligne $r scellée ! Score $score';
          } else {
            status = 'Tuiles placées';
          }
          // refill empty factory
          if (factories[fi].isEmpty) factories[fi] = List.generate(4, (_) => _random.nextInt(5));
        });
        return;
      }
    }
    setState(() => status = 'Aucun emplacement pour cette couleur');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('AZUL', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(10), child: Text('$status — Score $score', style: TextStyle(color: Colors.white70, fontSize: 13))),
        // Factories
        SizedBox(height: 90, child: ListView.builder(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 8),
          itemCount: 5, itemBuilder: (_, fi) => Container(
            width: 100, margin: EdgeInsets.only(right: 8), padding: EdgeInsets.all(6),
            decoration: BoxDecoration(color: Color(0xFF151B28), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
            child: Wrap(spacing: 4, runSpacing: 4, children: factories[fi].map((t) => GestureDetector(
              onTap: () => _take(fi, t),
              child: Container(width: 28, height: 28, decoration: BoxDecoration(color: _colors[t], shape: BoxShape.circle, border: Border.all(color: Colors.white24))),
            )).toList()),
          ))),
        SizedBox(height: 12),
        // Pattern lines
        ...List.generate(5, (r) => Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 3),
          child: Row(children: [
            ...List.generate(pattern[r].length, (i) {
              final v = pattern[r][i];
              return Container(width: 28, height: 28, margin: EdgeInsets.only(right: 3),
                decoration: BoxDecoration(color: v != null ? _colors[v] : Color(0xFF1A2030), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.white12)));
            }),
            Spacer(),
            // wall row
            ...List.generate(5, (c) => Container(width: 22, height: 22, margin: EdgeInsets.only(left: 2),
              decoration: BoxDecoration(color: wall[r][c] ? _colors[c] : Color(0xFF121820), borderRadius: BorderRadius.circular(3), border: Border.all(color: Colors.white10)))),
          ]),
        )),
      ])),
    );
  }
}

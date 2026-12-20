import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BandidosScreen extends StatefulWidget {
  const BandidosScreen({super.key});
  @override
  State<BandidosScreen> createState() => _BandidosScreenState();
}

class _BandidosScreenState extends State<BandidosScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  int score = 0;
  int round = 1;
  late List<int> cards;
  String status = 'Déjoue les bandits en jouant des cartes timing';
  bool over = false;

  @override
  void initState() { super.initState(); _deal(); }

  void _deal() {
    cards = List.generate(6, (_) => 1 + _random.nextInt(10));
    over = false;
    status = 'Manche $round — Déjoue les bandits en jouant des cartes timing';
    setState(() {});
  }

  void _play(int i) {
    if (over) return;
    setState(() {
      final v = cards.removeAt(i);
      score += v;
      cards.add(1 + _random.nextInt(10));
      status = '+$v → Score $score';
      if (score >= 50) { over = true; status = 'Objectif atteint ! $score pts'; }
      else if (round >= 8 && cards.isEmpty) { over = true; status = 'Fin — $score pts'; }
    });
  }

  void _next() {
    round++;
    if (round > 8) { setState(() { over = true; status = 'Partie terminée — $score'; }); return; }
    _deal();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('BANDIDOS', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 14)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: () { score=0; round=1; _deal(); })],
      ),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.all(14), child: Text(status, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center)),
        Expanded(child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.8),
          itemCount: cards.length,
          itemBuilder: (_, i) {
            final v = cards[i];
            final col = Color.lerp(const Color(0xFF5C6BC0), const Color(0xFF26A69A), v / 10)!;
            return GestureDetector(
              onTap: () => _play(i),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [col, Color.lerp(col, Colors.black, 0.35)!]),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white24),
                  boxShadow: [BoxShadow(color: col.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: Center(child: Text('$v', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900))),
              ),
            );
          },
        )),
        Padding(padding: const EdgeInsets.all(12), child: FilledButton(
          onPressed: over || cards.isEmpty ? _next : null,
          style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)),
          child: Text(over ? 'RECOMMENCER' : 'MANCHE SUIVANTE'),
        )),
      ])),
    );
  }
}

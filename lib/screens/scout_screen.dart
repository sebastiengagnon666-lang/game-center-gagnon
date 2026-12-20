import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ScoutScreen extends StatefulWidget {
  const ScoutScreen({super.key});
  @override
  State<ScoutScreen> createState() => _ScoutScreenState();
}

class _ScoutScreenState extends State<ScoutScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<int> hand;
  late List<int> table;
  int score = 0;
  String status = 'Pose une combinaison montante ou égale';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    final deck = List.generate(30, (i) => (i % 10) + 1)..shuffle(_random);
    hand = deck.take(8).toList()..sort();
    table = [];
    score = 0;
    status = 'Sélectionne des cartes (suite ou même valeur)';
    setState(() {});
  }

  final selected = <int>{};

  void _toggle(int i) {
    setState(() {
      if (selected.contains(i)) selected.remove(i); else selected.add(i);
    });
  }

  void _play() {
    if (selected.isEmpty) return;
    final cards = selected.map((i) => hand[i]).toList()..sort();
    bool ok = false;
    if (cards.length >= 2 && cards.every((c) => c == cards.first)) ok = true;
    if (cards.length >= 2) {
      ok = ok || List.generate(cards.length - 1, (i) => cards[i + 1] == cards[i] + 1).every((e) => e);
    }
    if (!ok) { setState(() => status = 'Combinaison invalide'); return; }
    if (table.isNotEmpty && cards.last <= table.last && cards.length <= table.length) {
      setState(() => status = 'Doit battre la table');
      return;
    }
    setState(() {
      final idxs = selected.toList()..sort((a,b)=>b.compareTo(a));
      for (final i in idxs) hand.removeAt(i);
      table = cards;
      score += cards.length;
      selected.clear();
      status = hand.isEmpty ? 'Gagné ! Score $score' : 'Posé — Score $score';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(title: Text('SCOUT', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: () { selected.clear(); _new(); })]),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Text(status, style: const TextStyle(color: Colors.white70))),
        if (table.isNotEmpty) Text('Table: ${table.join(" ")}', style: TextStyle(color: _gold)),
        const Spacer(),
        SizedBox(height: 110, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: hand.length, itemBuilder: (_, i) {
            final sel = selected.contains(i);
            return Padding(padding: const EdgeInsets.only(right: 8), child: GestureDetector(
              onTap: () => _toggle(i),
              child: Container(
                width: 60, height: 90,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: sel ? [const Color(0xFFFFD783), const Color(0xFFB8860B)] : [const Color(0xFF37474F), const Color(0xFF263238)]),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: sel ? _gold : Colors.white24, width: 2),
                ),
                child: Center(child: Text('${hand[i]}', style: TextStyle(color: sel ? Colors.black : Colors.white, fontSize: 24, fontWeight: FontWeight.w900))),
              ),
            ));
          })),
        Padding(padding: const EdgeInsets.all(16), child: FilledButton(onPressed: _play, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)), child: const Text('POSER'))),
      ])),
    );
  }
}

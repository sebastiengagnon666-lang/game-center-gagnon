import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Rummikub simplifié — groupes / suites, table + main.
class RummikubScreen extends StatefulWidget {
  const RummikubScreen({super.key});
  @override
  State<RummikubScreen> createState() => _RummikubScreenState();
}

class _RummikubScreenState extends State<RummikubScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  // tile: value 1-13, color 0-3
  late List<List<int>> deck;
  late List<List<int>> hand;
  late List<List<List<int>>> table; // melds
  String status = 'Pose un groupe (3+ même valeur) ou une suite';
  bool over = false;

  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    deck = [];
    for (var c = 0; c < 4; c++) {
      for (var v = 1; v <= 13; v++) {
        deck.add([v, c]);
        deck.add([v, c]);
      }
    }
    deck.shuffle(_random);
    hand = [];
    for (var i = 0; i < 14; i++) hand.add(deck.removeLast());
    hand.sort((a, b) => a[0].compareTo(b[0]));
    table = [];
    over = false;
    status = 'Pose des combinaisons, vide ta main';
    setState(() {});
  }

  Color _col(int c) =>
      [const Color(0xFFE53935), const Color(0xFF1E88E5), const Color(0xFF43A047), const Color(0xFF212121)][c];

  void _tryGroup() {
    final byVal = <int, List<List<int>>>{};
    for (final t in hand) {
      byVal.putIfAbsent(t[0], () => []).add(t);
    }
    for (final e in byVal.entries) {
      final unique = <int, List<int>>{};
      for (final t in e.value) {
        unique[t[1]] = t;
      }
      if (unique.length >= 3) {
        final meld = unique.values.take(3).toList();
        setState(() {
          for (final t in meld) hand.remove(t);
          table.add(meld);
          status = 'Groupe posé !';
          if (hand.isEmpty) {
            over = true;
            status = 'Gagné !';
          }
        });
        return;
      }
    }
    setState(() => status = 'Aucun groupe disponible');
  }

  void _tryRun() {
    for (var c = 0; c < 4; c++) {
      final same = hand.where((t) => t[1] == c).toList()
        ..sort((a, b) => a[0].compareTo(b[0]));
      // unique values
      final seen = <int, List<int>>{};
      for (final t in same) seen[t[0]] = t;
      final vals = seen.keys.toList()..sort();
      for (var i = 0; i <= vals.length - 3; i++) {
        if (vals[i + 1] == vals[i] + 1 && vals[i + 2] == vals[i] + 2) {
          final meld = [seen[vals[i]]!, seen[vals[i + 1]]!, seen[vals[i + 2]]!];
          setState(() {
            for (final t in meld) hand.remove(t);
            table.add(meld);
            status = 'Suite posée !';
            if (hand.isEmpty) {
              over = true;
              status = 'Gagné !';
            }
          });
          return;
        }
      }
    }
    setState(() => status = 'Aucune suite disponible');
  }

  void _draw() {
    if (deck.isEmpty || over) return;
    setState(() {
      hand.add(deck.removeLast());
      hand.sort((a, b) => a[0].compareTo(b[0]));
      status = 'Tuile piochée';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('RUMMIKUB', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(status, style: const TextStyle(color: Colors.white70, fontSize: 13), textAlign: TextAlign.center),
            ),
            if (table.isNotEmpty)
              SizedBox(
                height: 70,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: table
                      .map((m) => Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: const Color(0xFF151B28), borderRadius: BorderRadius.circular(8)),
                            child: Row(children: m.map(_tile).toList()),
                          ))
                      .toList(),
                ),
              ),
            const Spacer(),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: hand.length,
                itemBuilder: (_, i) => Padding(padding: const EdgeInsets.only(right: 6), child: _tile(hand[i], large: true)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(child: FilledButton(onPressed: over ? null : _tryGroup, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black), child: const Text('GROUPE'))),
                  const SizedBox(width: 8),
                  Expanded(child: FilledButton(onPressed: over ? null : _tryRun, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black), child: const Text('SUITE'))),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton(onPressed: over ? null : _draw, style: OutlinedButton.styleFrom(foregroundColor: _gold), child: const Text('PIOCHER'))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(List<int> t, {bool large = false}) {
    final w = large ? 48.0 : 28.0;
    final h = large ? 68.0 : 40.0;
    return Container(
      width: w,
      height: h,
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _col(t[1]), width: 2),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: const Offset(1, 2))],
      ),
      child: Center(
        child: Text('${t[0]}', style: TextStyle(color: _col(t[1]), fontWeight: FontWeight.w900, fontSize: large ? 20 : 12)),
      ),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Rami simplifié — suites et groupes, vider sa main.
/// 2 couleurs x 1-13 + jokers. Solo vs défausse.

class RamiScreen extends StatefulWidget {
  const RamiScreen({super.key});
  @override
  State<RamiScreen> createState() => _RamiScreenState();
}

class _RamiScreenState extends State<RamiScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();

  // card: value 1-13, suit 0-3, 0 value = joker
  late List<List<int>> _deck; // [value, suit]
  late List<List<int>> _hand;
  late List<List<int>> _discard;
  late List<List<List<int>>> _melds; // combinations on table
  String _status = 'Pioche ou prends la défausse, puis pose des combinaisons';
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    _deck = [];
    for (var s = 0; s < 4; s++) {
      for (var v = 1; v <= 13; v++) {
        _deck.add([v, s]);
      }
    }
    _deck.add([0, 0]); // joker
    _deck.add([0, 1]);
    _deck.shuffle(_random);
    _hand = [];
    for (var i = 0; i < 10; i++) _hand.add(_deck.removeLast());
    _hand.sort((a, b) => a[0].compareTo(b[0]));
    _discard = [_deck.removeLast()];
    _melds = [];
    _over = false;
    _status = 'Pioche, pose des suites/groupes, défausse';
    setState(() {});
  }

  void _drawDeck() {
    if (_over || _deck.isEmpty) return;
    setState(() {
      _hand.add(_deck.removeLast());
      _hand.sort((a, b) => a[0].compareTo(b[0]));
      _status = 'Carte piochée — pose ou défausse';
    });
  }

  void _drawDiscard() {
    if (_over || _discard.isEmpty) return;
    setState(() {
      _hand.add(_discard.removeLast());
      _hand.sort((a, b) => a[0].compareTo(b[0]));
      _status = 'Défausse prise';
    });
  }

  void _discardCard(int i) {
    if (_over) return;
    setState(() {
      _discard.add(_hand.removeAt(i));
      if (_hand.isEmpty) {
        _over = true;
        _status = 'Bravo ! Tu as vidé ta main';
      } else {
        _status = 'Défaussé — pioche à nouveau';
      }
    });
  }

  /// Essaye de poser un groupe (3+ même valeur) ou suite simple depuis la main
  void _tryMeld() {
    // Groupes
    final byVal = <int, List<List<int>>>{};
    for (final c in _hand) {
      if (c[0] == 0) continue;
      byVal.putIfAbsent(c[0], () => []).add(c);
    }
    for (final e in byVal.entries) {
      if (e.value.length >= 3) {
        setState(() {
          for (final c in e.value) _hand.remove(c);
          _melds.add(e.value);
          _status = 'Groupe posé !';
          if (_hand.isEmpty) { _over = true; _status = 'Gagné !'; }
        });
        return;
      }
    }
    // Suite même couleur (simplifié: 3+ consécutives même suit)
    for (var s = 0; s < 4; s++) {
      final same = _hand.where((c) => c[1] == s && c[0] > 0).toList()
        ..sort((a, b) => a[0].compareTo(b[0]));
      if (same.length < 3) continue;
      for (var i = 0; i <= same.length - 3; i++) {
        if (same[i + 1][0] == same[i][0] + 1 && same[i + 2][0] == same[i][0] + 2) {
          final meld = same.sublist(i, i + 3);
          setState(() {
            for (final c in meld) _hand.remove(c);
            _melds.add(meld);
            _status = 'Suite posée !';
            if (_hand.isEmpty) { _over = true; _status = 'Gagné !'; }
          });
          return;
        }
      }
    }
    setState(() => _status = 'Aucune combinaison possible');
  }

  Color _suitColor(int s) {
    switch (s) {
      case 0: return const Color(0xFFE53935);
      case 1: return const Color(0xFF1E88E5);
      case 2: return const Color(0xFF43A047);
      default: return const Color(0xFFFDD835);
    }
  }

  String _label(List<int> c) {
    if (c[0] == 0) return 'J';
    const faces = {1: 'A', 11: 'V', 12: 'D', 13: 'R'};
    return faces[c[0]] ?? '${c[0]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('RAMI', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _newGame)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 13), textAlign: TextAlign.center),
            ),
            // Melds
            if (_melds.isNotEmpty)
              SizedBox(
                height: 70,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: _melds.map((m) => Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: const Color(0xFF151B28), borderRadius: BorderRadius.circular(8)),
                    child: Row(children: m.map((c) => _smallCard(c)).toList()),
                  )).toList(),
                ),
              ),
            // Discard + deck
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _drawDeck,
                    child: Container(
                      width: 64, height: 90,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF3A2A10), Color(0xFF1A1508)]),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _gold.withOpacity(0.5)),
                      ),
                      child: const Center(child: Text('PILE', style: TextStyle(color: Color(0xFFFFD783), fontWeight: FontWeight.bold))),
                    ),
                  ),
                  const SizedBox(width: 20),
                  if (_discard.isNotEmpty)
                    GestureDetector(
                      onTap: _drawDiscard,
                      child: _cardWidget(_discard.last),
                    ),
                ],
              ),
            ),
            const Spacer(),
            // Hand
            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _hand.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onLongPress: () => _discardCard(i),
                    child: _cardWidget(_hand[i]),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _over ? null : _tryMeld,
                      style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
                      child: const Text('POSER COMBINAISON'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('Appui long = défausse', style: TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardWidget(List<int> c) {
    final col = c[0] == 0 ? const Color(0xFF7E57C2) : _suitColor(c[1]);
    return Container(
      width: 58, height: 84,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [col, Color.lerp(col, Colors.black, 0.4)!]),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white30),
        boxShadow: [BoxShadow(color: col.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Center(child: Text(_label(c), style: TextStyle(color: c[1] == 3 && c[0] != 0 ? Colors.black : Colors.white, fontSize: 22, fontWeight: FontWeight.w900))),
    );
  }

  Widget _smallCard(List<int> c) {
    final col = c[0] == 0 ? const Color(0xFF7E57C2) : _suitColor(c[1]);
    return Container(
      width: 28, height: 40, margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(4)),
      child: Center(child: Text(_label(c), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
    );
  }
}

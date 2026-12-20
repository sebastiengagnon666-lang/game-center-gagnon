import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Skip-Bo simplifié — construire des piles 1→12, jokers (Skip-Bo) utiles partout.

class SkipBoScreen extends StatefulWidget {
  const SkipBoScreen({super.key});
  @override
  State<SkipBoScreen> createState() => _SkipBoScreenState();
}

class _SkipBoScreenState extends State<SkipBoScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();

  late List<int> _stock;          // 0 = Skip-Bo (joker)
  late List<int> _hand;           // 5 cartes
  late List<List<int>> _build;    // 4 piles de construction (1-12)
  late List<int> _discard;        // pile de défausse simple
  int _score = 0;
  String _status = 'Joue une carte sur une pile (1→12) ou défausse';

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    // Deck : 1-12 × 12 + 18 Skip-Bo
    _stock = [];
    for (var n = 1; n <= 12; n++) {
      for (var i = 0; i < 12; i++) _stock.add(n);
    }
    for (var i = 0; i < 18; i++) _stock.add(0);
    _stock.shuffle(_random);
    _hand = [];
    _fillHand();
    _build = [[], [], [], []];
    _discard = [];
    _score = 0;
    _status = 'Joue une carte sur une pile (suite 1→12) ou défausse';
    setState(() {});
  }

  void _fillHand() {
    while (_hand.length < 5 && _stock.isNotEmpty) {
      _hand.add(_stock.removeLast());
    }
  }

  bool _canPlayOn(int card, List<int> pile) {
    if (card == 0) return pile.length < 12; // Skip-Bo
    final next = pile.length + 1;
    return card == next && pile.length < 12;
  }

  void _play(int handIndex, int pileIndex) {
    final card = _hand[handIndex];
    if (!_canPlayOn(card, _build[pileIndex])) return;
    setState(() {
      _hand.removeAt(handIndex);
      final value = card == 0 ? _build[pileIndex].length + 1 : card;
      _build[pileIndex].add(value);
      if (_build[pileIndex].length == 12) {
        _score += 1;
        _build[pileIndex].clear();
        _status = 'Pile terminée ! +1 point';
      }
      _fillHand();
      if (_hand.isEmpty && _stock.isEmpty) {
        _status = 'Partie terminée — Score : $_score';
      }
    });
  }

  void _discardCard(int handIndex) {
    setState(() {
      _discard.add(_hand.removeAt(handIndex));
      _fillHand();
      _status = 'Carte défaussée';
    });
  }

  Color _colorFor(int v) {
    if (v == 0) return const Color(0xFF7E57C2);
    final hues = [0, 30, 60, 120, 180, 210, 260, 300];
    return HSLColor.fromAHSL(1, (hues[(v - 1) % hues.length]).toDouble(), 0.65, 0.45).toColor();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('SKIP-BO', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _newGame),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(child: Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 13))),
                  Text('Score $_score', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            // Build piles
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: List.generate(4, (i) {
                  final pile = _build[i];
                  return Expanded(
                    child: Container(
                      height: 110,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151B28),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(pile.isEmpty ? '—' : '${pile.length}/12',
                              style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          if (pile.isNotEmpty)
                            _miniCard(pile.last)
                          else
                            Text('1', style: TextStyle(color: Colors.white24, fontSize: 20)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Text('Ta main (tape une carte puis une pile)', style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _hand.length,
                itemBuilder: (context, i) {
                  final card = _hand[i];
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => _showPlayOptions(i),
                          child: _cardWidget(card),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: () => _discardCard(i),
                          child: Text('Défausser', style: TextStyle(color: Colors.white38, fontSize: 11)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPlayOptions(int handIndex) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151B2A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Jouer sur quelle pile ?', style: GoogleFonts.cinzel(color: _gold, fontSize: 16)),
              const SizedBox(height: 14),
              Row(
                children: List.generate(4, (p) {
                  final can = _canPlayOn(_hand[handIndex], _build[p]);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ElevatedButton(
                        onPressed: can
                            ? () {
                                Navigator.pop(ctx);
                                _play(handIndex, p);
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: can ? _gold : Colors.grey.shade800,
                          foregroundColor: Colors.black,
                        ),
                        child: Text('${_build[p].length + 1}'),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _cardWidget(int v) {
    final label = v == 0 ? 'SB' : '$v';
    return Container(
      width: 68,
      height: 96,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_colorFor(v), Color.lerp(_colorFor(v), Colors.black, 0.4)!],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white30, width: 1.5),
        boxShadow: [
          BoxShadow(color: _colorFor(v).withOpacity(0.45), blurRadius: 12, offset: const Offset(0, 5)),
          const BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(2, 3)),
        ],
      ),
      child: Center(
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
      ),
    );
  }

  Widget _miniCard(int v) {
    return Container(
      width: 36,
      height: 48,
      decoration: BoxDecoration(
        color: _colorFor(v),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white24),
      ),
      child: Center(child: Text(v == 0 ? 'SB' : '$v', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
    );
  }
}

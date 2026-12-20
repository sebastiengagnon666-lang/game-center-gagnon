import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// 6 qui prend ! — version solo simplifiée.
/// Cartes 1-104. 4 rangées. Si tu poses la 6e carte d'une rangée, tu prends les têtes de bœuf.

class SixQuiPrendScreen extends StatefulWidget {
  const SixQuiPrendScreen({super.key});
  @override
  State<SixQuiPrendScreen> createState() => _SixQuiPrendScreenState();
}

class _SixQuiPrendScreenState extends State<SixQuiPrendScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();

  late List<int> _deck;
  late List<int> _hand;
  late List<List<int>> _rows; // 4 rows
  int _score = 0; // têtes prises (plus bas = mieux)
  bool _over = false;
  String _status = 'Choisis une carte à jouer';

  int _heads(int card) {
    if (card == 55) return 7;
    if (card % 11 == 0) return 5;
    if (card % 10 == 0) return 3;
    if (card % 5 == 0) return 2;
    return 1;
  }

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    _deck = List.generate(104, (i) => i + 1)..shuffle(_random);
    _hand = _deck.sublist(0, 10);
    _deck = _deck.sublist(10);
    _rows = List.generate(4, (_) => [_deck.removeLast()]);
    _score = 0;
    _over = false;
    _status = 'Choisis une carte — elle ira sur la rangée la plus proche';
    setState(() {});
  }

  void _play(int card) {
    if (_over || !_hand.contains(card)) return;
    // Trouver la rangée : plus grande carte < card, la plus proche
    int? bestRow;
    int bestDiff = 999;
    for (var i = 0; i < 4; i++) {
      final last = _rows[i].last;
      if (last < card) {
        final d = card - last;
        if (d < bestDiff) {
          bestDiff = d;
          bestRow = i;
        }
      }
    }

    setState(() {
      _hand.remove(card);
      if (bestRow == null) {
        // Doit prendre une rangée (la moins chère)
        var minH = 999;
        var minI = 0;
        for (var i = 0; i < 4; i++) {
          final h = _rows[i].fold(0, (s, c) => s + _heads(c));
          if (h < minH) { minH = h; minI = i; }
        }
        _score += minH;
        _rows[minI] = [card];
        _status = 'Aucune rangée possible — tu prends $minH têtes';
      } else {
        _rows[bestRow].add(card);
        if (_rows[bestRow].length >= 6) {
          final h = _rows[bestRow].sublist(0, 5).fold(0, (s, c) => s + _heads(c));
          _score += h;
          _rows[bestRow] = [card];
          _status = '6e carte ! +$h têtes';
        } else {
          _status = 'Carte posée sur la rangée ${bestRow + 1}';
        }
      }
      if (_hand.isEmpty) {
        _over = true;
        _status = 'Terminé ! Têtes : $_score (moins = mieux)';
      }
    });
  }

  Color _cardCol(int c) {
    final h = _heads(c);
    if (h >= 5) return const Color(0xFFC62828);
    if (h >= 3) return const Color(0xFFEF6C00);
    if (h >= 2) return const Color(0xFFF9A825);
    return const Color(0xFF1565C0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('6 QUI PREND !', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _newGame)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(child: Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 13))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF1A2030), borderRadius: BorderRadius.circular(20), border: Border.all(color: _gold.withOpacity(0.4))),
                    child: Text('$_score têtes', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            // Rows
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: 4,
                itemBuilder: (_, i) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121820),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 24, child: Text('${i + 1}', style: TextStyle(color: _gold, fontWeight: FontWeight.bold))),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _rows[i].map((c) => _miniCard(c)).toList(),
                            ),
                          ),
                        ),
                        Text('${_rows[i].length}/6', style: const TextStyle(color: Colors.white38, fontSize: 11)),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Hand
            Container(
              height: 120,
              padding: const EdgeInsets.symmetric(vertical: 10),
              color: const Color(0xFF0F1420),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _hand.length,
                itemBuilder: (_, i) {
                  final c = _hand[i];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: _over ? null : () => _play(c),
                      child: _cardWidget(c),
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

  Widget _cardWidget(int c) {
    final col = _cardCol(c);
    return Container(
      width: 58,
      height: 84,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [col, Color.lerp(col, Colors.black, 0.4)!]),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white30, width: 1.4),
        boxShadow: [BoxShadow(color: col.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$c', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          Text('${_heads(c)}🐂', style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _miniCard(int c) {
    final col = _cardCol(c);
    return Container(
      width: 36,
      height: 48,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: col,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white24),
      ),
      child: Center(child: Text('$c', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
    );
  }
}

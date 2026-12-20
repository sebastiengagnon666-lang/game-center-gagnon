import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Skyjo simplifié — grille 3x4, retourner / échanger, minimiser le score.
/// Cartes -2 à 12. Objectif : plus bas score à la fin.

class SkyjoScreen extends StatefulWidget {
  const SkyjoScreen({super.key});
  @override
  State<SkyjoScreen> createState() => _SkyjoScreenState();
}

class _SkyjoScreenState extends State<SkyjoScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();

  late List<int> _deck;
  late List<List<int?>> _grid; // 3 rows x 4 cols, null = face down value still in list
  late List<List<bool>> _revealed;
  int? _draw;
  bool _drew = false;
  bool _gameOver = false;
  String _status = 'Retourne 2 cartes pour commencer';

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  List<int> _buildDeck() {
    final d = <int>[];
    // approx distribution simplified
    d.addAll(List.filled(5, -2));
    d.addAll(List.filled(10, -1));
    d.addAll(List.filled(15, 0));
    for (var v = 1; v <= 12; v++) {
      d.addAll(List.filled(10, v));
    }
    d.shuffle(_random);
    return d;
  }

  void _newGame() {
    _deck = _buildDeck();
    _grid = List.generate(3, (_) => List.generate(4, (_) => _deck.removeLast()));
    _revealed = List.generate(3, (_) => List.filled(4, false));
    _draw = null;
    _drew = false;
    _gameOver = false;
    _status = 'Retourne 2 cartes, puis pioche ou échange';
    setState(() {});
  }

  int get _revealedCount {
    var n = 0;
    for (final row in _revealed) {
      for (final v in row) if (v) n++;
    }
    return n;
  }

  int get _score {
    var s = 0;
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 4; c++) {
        if (_revealed[r][c] && _grid[r][c] != null) s += _grid[r][c]!;
      }
    }
    return s;
  }

  void _tapCell(int r, int c) {
    if (_gameOver) return;
    if (!_revealed[r][c] && _revealedCount < 2 && _draw == null) {
      setState(() {
        _revealed[r][c] = true;
        if (_revealedCount >= 2) _status = 'Pioche une carte';
      });
      return;
    }
    if (_draw != null && _revealed[r][c]) {
      // replace revealed card
      setState(() {
        _grid[r][c] = _draw;
        _draw = null;
        _drew = false;
        _status = 'Carte placée. Pioche ou continue.';
        _checkEnd();
      });
    } else if (_draw != null && !_revealed[r][c]) {
      // flip and replace
      setState(() {
        _revealed[r][c] = true;
        _grid[r][c] = _draw;
        _draw = null;
        _drew = false;
        _status = 'Carte placée.';
        _checkEnd();
      });
    }
  }

  void _drawCard() {
    if (_gameOver || _deck.isEmpty || _revealedCount < 2) return;
    setState(() {
      _draw = _deck.removeLast();
      _drew = true;
      _status = 'Garde (tape une case) ou défausse';
    });
  }

  void _discardDraw() {
    if (_draw == null) return;
    setState(() {
      _draw = null;
      _drew = false;
      _status = 'Défaussé. Pioche à nouveau.';
    });
  }

  void _checkEnd() {
    if (_revealed.every((row) => row.every((v) => v))) {
      _gameOver = true;
      _status = 'Terminé ! Score : $_score (plus bas = mieux)';
    }
  }

  Color _cardColor(int? v) {
    if (v == null) return const Color(0xFF2A2A3A);
    if (v < 0) return const Color(0xFF1565C0);
    if (v == 0) return const Color(0xFF2E7D32);
    if (v <= 6) return const Color(0xFFF9A825);
    return const Color(0xFFC62828);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('SKYJO', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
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
                  Text('Score $_score', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            // Grid
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (r) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (c) {
                        final rev = _revealed[r][c];
                        final val = _grid[r][c];
                        return GestureDetector(
                          onTap: () => _tapCell(r, c),
                          child: Container(
                            width: 70,
                            height: 96,
                            margin: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: rev
                                    ? [_cardColor(val), Color.lerp(_cardColor(val), Colors.black, 0.35)!]
                                    : [const Color(0xFF3A2A10), const Color(0xFF1A1508)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: rev ? Colors.white30 : _gold.withOpacity(0.4), width: 1.5),
                              boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 6, offset: const Offset(2, 3))],
                            ),
                            child: Center(
                              child: Text(
                                rev ? '$val' : '?',
                                style: TextStyle(
                                  color: rev && (val ?? 0) >= 7 ? Colors.white : (rev ? Colors.black87 : _gold),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  }),
                ),
              ),
            ),
            // Draw area
            if (_draw != null)
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF151B28),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _gold.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Carte piochée : ', style: TextStyle(color: Colors.white70)),
                    Container(
                      width: 50,
                      height: 68,
                      decoration: BoxDecoration(
                        color: _cardColor(_draw),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(child: Text('$_draw', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20))),
                    ),
                    const SizedBox(width: 16),
                    TextButton(onPressed: _discardDraw, child: Text('Défausser', style: TextStyle(color: _gold))),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: FilledButton(
                onPressed: _revealedCount >= 2 && _draw == null && !_gameOver ? _drawCard : null,
                style: FilledButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('PIOCHER', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

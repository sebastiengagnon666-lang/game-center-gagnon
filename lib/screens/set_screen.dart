import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// SET — jeu de pattern matching (version simplifiée jouable)
/// 3 attributs × 3 valeurs = 81 cartes. Trouver des sets de 3.

enum SetShape { ovale, losange, vague }
enum SetColor { rouge, vert, violet }
enum SetFill { plein, hachure, vide }
enum SetCount { un, deux, trois }

class SetCard {
  final SetShape shape;
  final SetColor color;
  final SetFill fill;
  final SetCount count;
  const SetCard(this.shape, this.color, this.fill, this.count);

  static bool isSet(SetCard a, SetCard b, SetCard c) {
    bool allSameOrAllDiff<T>(T x, T y, T z) =>
        (x == y && y == z) || (x != y && y != z && x != z);
    return allSameOrAllDiff(a.shape, b.shape, c.shape) &&
        allSameOrAllDiff(a.color, b.color, c.color) &&
        allSameOrAllDiff(a.fill, b.fill, c.fill) &&
        allSameOrAllDiff(a.count, b.count, c.count);
  }
}

class SetScreen extends StatefulWidget {
  const SetScreen({super.key});
  @override
  State<SetScreen> createState() => _SetScreenState();
}

class _SetScreenState extends State<SetScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();

  late List<SetCard> _deck;
  late List<SetCard> _board; // 12 cartes
  final Set<int> _selected = {};
  int _score = 0;
  int _setsFound = 0;
  String _message = 'Trouve un SET de 3 cartes';

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  List<SetCard> _buildDeck() {
    final cards = <SetCard>[];
    for (final s in SetShape.values) {
      for (final c in SetColor.values) {
        for (final f in SetFill.values) {
          for (final n in SetCount.values) {
            cards.add(SetCard(s, c, f, n));
          }
        }
      }
    }
    cards.shuffle(_random);
    return cards;
  }

  void _newGame() {
    _deck = _buildDeck();
    _board = _deck.sublist(0, 12);
    _deck = _deck.sublist(12);
    _selected.clear();
    _score = 0;
    _setsFound = 0;
    _message = 'Trouve un SET de 3 cartes';
    setState(() {});
  }

  void _toggle(int index) {
    setState(() {
      if (_selected.contains(index)) {
        _selected.remove(index);
      } else if (_selected.length < 3) {
        _selected.add(index);
      }
      if (_selected.length == 3) {
        final idxs = _selected.toList();
        final a = _board[idxs[0]];
        final b = _board[idxs[1]];
        final c = _board[idxs[2]];
        if (SetCard.isSet(a, b, c)) {
          _score += 1;
          _setsFound++;
          _message = 'SET trouvé ! +1';
          // Remplacer les 3 cartes
          idxs.sort((x, y) => y.compareTo(x));
          for (final i in idxs) {
            if (_deck.isNotEmpty) {
              _board[i] = _deck.removeAt(0);
            } else {
              _board.removeAt(i);
            }
          }
          // Si moins de 12 et deck non vide, compléter
          while (_board.length < 12 && _deck.isNotEmpty) {
            _board.add(_deck.removeAt(0));
          }
          if (_board.length < 3 || (!_hasAnySet() && _deck.isEmpty)) {
            _message = 'Partie terminée ! Score : $_score';
          }
        } else {
          _message = 'Ce n’est pas un SET';
        }
        _selected.clear();
      }
    });
  }

  bool _hasAnySet() {
    for (var i = 0; i < _board.length; i++) {
      for (var j = i + 1; j < _board.length; j++) {
        for (var k = j + 1; k < _board.length; k++) {
          if (SetCard.isSet(_board[i], _board[j], _board[k])) return true;
        }
      }
    }
    return false;
  }

  Color _colorOf(SetColor c) {
    switch (c) {
      case SetColor.rouge: return const Color(0xFFE53935);
      case SetColor.vert: return const Color(0xFF43A047);
      case SetColor.violet: return const Color(0xFF8E24AA);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('SET', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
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
                  Expanded(child: Text(_message, style: const TextStyle(color: Colors.white70))),
                  Text('Sets : $_setsFound  |  Score : $_score', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _board.length,
                itemBuilder: (context, i) {
                  final card = _board[i];
                  final selected = _selected.contains(i);
                  return GestureDetector(
                    onTap: () => _toggle(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A2030),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? _gold : Colors.white12,
                          width: selected ? 3 : 1,
                        ),
                      ),
                      child: CustomPaint(
                        painter: _SetCardPainter(card, _colorOf(card.color)),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Un SET = 3 cartes où chaque attribut (forme, couleur, remplissage, nombre) est soit identique, soit entièrement différent.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetCardPainter extends CustomPainter {
  final SetCard card;
  final Color color;
  _SetCardPainter(this.card, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = card.fill == SetFill.vide ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = 2.5;

    final count = card.count.index + 1;
    final spacing = size.height / (count + 1);

    for (var i = 0; i < count; i++) {
      final cy = spacing * (i + 1);
      final cx = size.width / 2;
      final w = size.width * 0.55;
      final h = size.height * 0.18;

      Path path;
      switch (card.shape) {
        case SetShape.ovale:
          path = Path()..addOval(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h));
          break;
        case SetShape.losange:
          path = Path()
            ..moveTo(cx, cy - h / 2)
            ..lineTo(cx + w / 2, cy)
            ..lineTo(cx, cy + h / 2)
            ..lineTo(cx - w / 2, cy)
            ..close();
          break;
        case SetShape.vague:
          path = Path()
            ..moveTo(cx - w / 2, cy)
            ..quadraticBezierTo(cx - w / 4, cy - h / 2, cx, cy)
            ..quadraticBezierTo(cx + w / 4, cy + h / 2, cx + w / 2, cy)
            ..quadraticBezierTo(cx + w / 4, cy - h / 2, cx, cy)
            ..quadraticBezierTo(cx - w / 4, cy + h / 2, cx - w / 2, cy)
            ..close();
          break;
      }

      if (card.fill == SetFill.hachure) {
        canvas.save();
        canvas.clipPath(path);
        final hatch = Paint()
          ..color = color
          ..strokeWidth = 1.5;
        for (var x = 0.0; x < size.width; x += 6) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), hatch);
        }
        canvas.restore();
        final stroke = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawPath(path, stroke);
      } else {
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SetCardPainter old) => old.card != card;
}

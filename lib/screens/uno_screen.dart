import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum UnoColor { rouge, bleu, vert, jaune, special }
enum UnoType { nombre, plus2, sens, skip, joker, plus4 }

class UnoCard {
  final UnoColor color;
  final UnoType type;
  final int? value; // 0-9 pour les nombres

  const UnoCard(this.color, this.type, [this.value]);

  bool canPlayOn(UnoCard top, UnoColor? currentWildColor) {
    if (type == UnoType.joker || type == UnoType.plus4) return true;
    final effectiveColor = top.type == UnoType.joker || top.type == UnoType.plus4
        ? (currentWildColor ?? top.color)
        : top.color;
    if (color == effectiveColor) return true;
    if (type == top.type && type != UnoType.nombre) return true;
    if (type == UnoType.nombre && top.type == UnoType.nombre && value == top.value) return true;
    return false;
  }

  String get label {
    switch (type) {
      case UnoType.nombre: return '$value';
      case UnoType.plus2: return '+2';
      case UnoType.sens: return '↺';
      case UnoType.skip: return '⛔';
      case UnoType.joker: return '★';
      case UnoType.plus4: return '+4';
    }
  }

  Color get displayColor {
    switch (color) {
      case UnoColor.rouge: return const Color(0xFFE53935);
      case UnoColor.bleu: return const Color(0xFF1E88E5);
      case UnoColor.vert: return const Color(0xFF43A047);
      case UnoColor.jaune: return const Color(0xFFFDD835);
      case UnoColor.special: return const Color(0xFF212121);
    }
  }
}

class UnoScreen extends StatefulWidget {
  const UnoScreen({super.key});
  @override
  State<UnoScreen> createState() => _UnoScreenState();
}

class _UnoScreenState extends State<UnoScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();

  late List<UnoCard> _deck;
  late List<UnoCard> _discard;
  late List<UnoCard> _playerHand;
  late List<UnoCard> _aiHand;
  UnoColor? _wildColor;
  bool _playerTurn = true;
  bool _gameOver = false;
  String _status = 'À toi de jouer';
  bool _mustDraw = false;
  int _drawPenalty = 0;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  List<UnoCard> _buildDeck() {
    final cards = <UnoCard>[];
    for (final c in [UnoColor.rouge, UnoColor.bleu, UnoColor.vert, UnoColor.jaune]) {
      cards.add(UnoCard(c, UnoType.nombre, 0));
      for (var v = 1; v <= 9; v++) {
        cards.add(UnoCard(c, UnoType.nombre, v));
        cards.add(UnoCard(c, UnoType.nombre, v));
      }
      for (final t in [UnoType.plus2, UnoType.sens, UnoType.skip]) {
        cards.add(UnoCard(c, t));
        cards.add(UnoCard(c, t));
      }
    }
    for (var i = 0; i < 4; i++) {
      cards.add(const UnoCard(UnoColor.special, UnoType.joker));
      cards.add(const UnoCard(UnoColor.special, UnoType.plus4));
    }
    cards.shuffle(_random);
    return cards;
  }

  void _newGame() {
    _deck = _buildDeck();
    _playerHand = [];
    _aiHand = [];
    for (var i = 0; i < 7; i++) {
      _playerHand.add(_deck.removeLast());
      _aiHand.add(_deck.removeLast());
    }
    // Première carte non spéciale
    UnoCard first;
    do {
      first = _deck.removeLast();
    } while (first.type == UnoType.joker || first.type == UnoType.plus4);
    _discard = [first];
    _wildColor = null;
    _playerTurn = true;
    _gameOver = false;
    _mustDraw = false;
    _drawPenalty = 0;
    _status = 'À toi de jouer';
    setState(() {});
  }

  UnoCard get _top => _discard.last;

  void _playCard(UnoCard card, {UnoColor? chosenColor}) {
    if (_gameOver || !_playerTurn) return;
    if (!card.canPlayOn(_top, _wildColor)) return;

    setState(() {
      _playerHand.remove(card);
      _discard.add(card);
      _wildColor = (card.type == UnoType.joker || card.type == UnoType.plus4) ? chosenColor : null;
      _applyEffect(card, isPlayer: true);
      if (_playerHand.isEmpty) {
        _gameOver = true;
        _status = 'Tu as gagné !';
        return;
      }
      _playerTurn = false;
      _status = 'Tour de l’ordinateur...';
    });

    Future.delayed(const Duration(milliseconds: 900), _aiTurn);
  }

  void _applyEffect(UnoCard card, {required bool isPlayer}) {
    switch (card.type) {
      case UnoType.plus2:
        _drawPenalty += 2;
        _mustDraw = true;
        break;
      case UnoType.plus4:
        _drawPenalty += 4;
        _mustDraw = true;
        break;
      case UnoType.skip:
      case UnoType.sens:
        // En 1v1, skip/sens = rejouer
        if (isPlayer) {
          _playerTurn = true;
          _status = 'Tu rejoues !';
        }
        break;
      default:
        break;
    }
  }

  void _drawCard() {
    if (_gameOver || !_playerTurn) return;
    setState(() {
      if (_deck.isEmpty) _reshuffle();
      final count = _mustDraw ? _drawPenalty : 1;
      for (var i = 0; i < count; i++) {
        if (_deck.isEmpty) _reshuffle();
        if (_deck.isNotEmpty) _playerHand.add(_deck.removeLast());
      }
      _mustDraw = false;
      _drawPenalty = 0;
      _playerTurn = false;
      _status = 'Tour de l’ordinateur...';
    });
    Future.delayed(const Duration(milliseconds: 900), _aiTurn);
  }

  void _reshuffle() {
    if (_discard.length <= 1) return;
    final top = _discard.removeLast();
    _deck = List.from(_discard)..shuffle(_random);
    _discard = [top];
  }

  void _aiTurn() {
    if (_gameOver) return;

    // Gérer pénalité
    if (_mustDraw) {
      setState(() {
        final count = _drawPenalty;
        for (var i = 0; i < count; i++) {
          if (_deck.isEmpty) _reshuffle();
          if (_deck.isNotEmpty) _aiHand.add(_deck.removeLast());
        }
        _mustDraw = false;
        _drawPenalty = 0;
        _playerTurn = true;
        _status = 'À toi de jouer';
      });
      return;
    }

    // Chercher une carte jouable
    UnoCard? playable;
    for (final c in _aiHand) {
      if (c.canPlayOn(_top, _wildColor)) {
        playable = c;
        break;
      }
    }

    if (playable != null) {
      setState(() {
        _aiHand.remove(playable);
        _discard.add(playable!);
        if (playable.type == UnoType.joker || playable.type == UnoType.plus4) {
          // IA choisit la couleur la plus fréquente dans sa main
          final counts = <UnoColor, int>{};
          for (final c in _aiHand) {
            if (c.color != UnoColor.special) counts[c.color] = (counts[c.color] ?? 0) + 1;
          }
          _wildColor = counts.entries.isEmpty
              ? UnoColor.rouge
              : counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
        } else {
          _wildColor = null;
        }
        _applyEffect(playable, isPlayer: false);
        if (_aiHand.isEmpty) {
          _gameOver = true;
          _status = 'L’ordinateur a gagné...';
          return;
        }
        // Si skip/sens, l’IA rejoue
        if (playable.type == UnoType.skip || playable.type == UnoType.sens) {
          _status = 'L’ordinateur rejoue...';
          Future.delayed(const Duration(milliseconds: 800), _aiTurn);
          return;
        }
        _playerTurn = true;
        _status = 'À toi de jouer';
      });
    } else {
      // Pioche
      setState(() {
        if (_deck.isEmpty) _reshuffle();
        if (_deck.isNotEmpty) _aiHand.add(_deck.removeLast());
        _playerTurn = true;
        _status = 'À toi de jouer';
      });
    }
  }

  void _chooseWildColor(UnoCard card) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A2030),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Choisis une couleur', style: GoogleFonts.cinzel(color: _gold, fontSize: 18)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _colorButton(UnoColor.rouge, card),
                _colorButton(UnoColor.bleu, card),
                _colorButton(UnoColor.vert, card),
                _colorButton(UnoColor.jaune, card),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _colorButton(UnoColor color, UnoCard card) {
    final colors = {
      UnoColor.rouge: Colors.red,
      UnoColor.bleu: Colors.blue,
      UnoColor.vert: Colors.green,
      UnoColor.jaune: Colors.yellow.shade700,
    };
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        _playCard(card, chosenColor: color);
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(color: colors[color], shape: BoxShape.circle, border: Border.all(color: Colors.white24, width: 2)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('UNO', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _newGame),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Status + AI hand count
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(child: Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 14))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF171D2A), borderRadius: BorderRadius.circular(20)),
                    child: Text('IA : ${_aiHand.length} cartes', style: TextStyle(color: _gold, fontSize: 13)),
                  ),
                ],
              ),
            ),
            // Discard pile
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_wildColor != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Couleur : ${_wildColor!.name.toUpperCase()}',
                          style: TextStyle(color: _gold, fontWeight: FontWeight.bold),
                        ),
                      ),
                    _buildCardWidget(_top, large: true),
                    const SizedBox(height: 16),
                    if (_playerTurn && !_gameOver)
                      OutlinedButton.icon(
                        onPressed: _drawCard,
                        icon: const Icon(Icons.add),
                        label: Text(_mustDraw ? 'Piocher $_drawPenalty' : 'Piocher'),
                        style: OutlinedButton.styleFrom(foregroundColor: _gold),
                      ),
                  ],
                ),
              ),
            ),
            // Player hand
            Container(
              height: 140,
              padding: const EdgeInsets.symmetric(vertical: 10),
              color: const Color(0xFF0F131C),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _playerHand.length,
                itemBuilder: (context, i) {
                  final card = _playerHand[i];
                  final canPlay = _playerTurn && !_gameOver && !_mustDraw && card.canPlayOn(_top, _wildColor);
                  return GestureDetector(
                    onTap: canPlay
                        ? () {
                            if (card.type == UnoType.joker || card.type == UnoType.plus4) {
                              _chooseWildColor(card);
                            } else {
                              _playCard(card);
                            }
                          }
                        : null,
                    child: Opacity(
                      opacity: canPlay || !_playerTurn ? 1.0 : 0.45,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildCardWidget(card),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_gameOver)
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: _newGame,
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black),
                  child: const Text('RECOMMENCER'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardWidget(UnoCard card, {bool large = false}) {
    final w = large ? 100.0 : 70.0;
    final h = large ? 145.0 : 100.0;
    final isYellow = card.color == UnoColor.jaune;
    final textColor = isYellow ? Colors.black87 : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: w,
      height: h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            card.displayColor,
            Color.lerp(card.displayColor, Colors.black, 0.35)!,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.8),
        boxShadow: [
          BoxShadow(
            color: card.displayColor.withOpacity(0.45),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
          const BoxShadow(
            color: Colors.black54,
            blurRadius: 8,
            offset: Offset(2, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Oval center
          Center(
            child: Container(
              width: w * 0.72,
              height: h * 0.55,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(w),
              ),
              child: Center(
                child: Text(
                  card.label,
                  style: TextStyle(
                    color: card.displayColor,
                    fontSize: large ? 34 : 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),
          ),
          // Corner values
          Positioned(
            top: 6,
            left: 8,
            child: Text(card.label, style: TextStyle(color: textColor, fontSize: large ? 14 : 11, fontWeight: FontWeight.bold)),
          ),
          Positioned(
            bottom: 6,
            right: 8,
            child: Transform.rotate(
              angle: 3.1416,
              child: Text(card.label, style: TextStyle(color: textColor, fontSize: large ? 14 : 11, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}


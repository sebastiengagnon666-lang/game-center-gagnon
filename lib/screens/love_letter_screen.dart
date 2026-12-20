import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Love Letter — version simplifiée 1v1 contre l’IA
/// Cartes : 1 Garde, 2 Prêtre, 3 Baron, 4 Servante, 5 Prince, 6 Roi, 7 Comtesse, 8 Princesse

class LLCard {
  final int value;
  final String name;
  final String effect;
  const LLCard(this.value, this.name, this.effect);
}

const List<LLCard> _cardDefs = [
  LLCard(1, 'Garde', 'Devine la carte de l’adversaire (sauf Garde)'),
  LLCard(2, 'Prêtre', 'Regarde la main de l’adversaire'),
  LLCard(3, 'Baron', 'Comparez vos mains : le plus faible est éliminé'),
  LLCard(4, 'Servante', 'Tu es protégé jusqu’à ton prochain tour'),
  LLCard(5, 'Prince', 'L’adversaire défausse sa main et en pioche une nouvelle'),
  LLCard(6, 'Roi', 'Échangez vos mains'),
  LLCard(7, 'Comtesse', 'Doit être jouée si tu as aussi le Roi ou le Prince'),
  LLCard(8, 'Princesse', 'Si tu la défausses, tu es éliminé'),
];

class LoveLetterScreen extends StatefulWidget {
  const LoveLetterScreen({super.key});
  @override
  State<LoveLetterScreen> createState() => _LoveLetterScreenState();
}

class _LoveLetterScreenState extends State<LoveLetterScreen> {
  static const _gold = Color(0xFFFFD783);
  static const _bg = Color(0xFF0B0E17);
  final _random = Random();

  late List<LLCard> _deck;
  late List<LLCard> _playerHand;
  late List<LLCard> _aiHand;
  late List<LLCard> _discard;
  bool _playerProtected = false;
  bool _aiProtected = false;
  bool _playerTurn = true;
  bool _gameOver = false;
  String _status = '';
  String? _reveal; // pour Prêtre
  int _tokensPlayer = 0;
  int _tokensAI = 0;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  List<LLCard> _buildDeck() {
    final d = <LLCard>[];
    // 5 Gardes, 2 de chaque 2-5, 1 de 6-8
    for (var i = 0; i < 5; i++) d.add(_cardDefs[0]);
    for (var i = 0; i < 2; i++) {
      d.add(_cardDefs[1]);
      d.add(_cardDefs[2]);
      d.add(_cardDefs[3]);
      d.add(_cardDefs[4]);
    }
    d.add(_cardDefs[5]);
    d.add(_cardDefs[6]);
    d.add(_cardDefs[7]);
    d.shuffle(_random);
    return d;
  }

  void _newRound() {
    _deck = _buildDeck();
    // 1 carte retirée face cachée
    if (_deck.isNotEmpty) _deck.removeLast();
    _playerHand = [_deck.removeLast()];
    _aiHand = [_deck.removeLast()];
    _discard = [];
    _playerProtected = false;
    _aiProtected = false;
    _playerTurn = true;
    _gameOver = false;
    _reveal = null;
    _status = 'Pioche et joue une carte';
    // Joueur pioche
    if (_deck.isNotEmpty) _playerHand.add(_deck.removeLast());
    setState(() {});
  }

  void _newGame() {
    _tokensPlayer = 0;
    _tokensAI = 0;
    _newRound();
  }

  void _play(LLCard card) {
    if (_gameOver || !_playerTurn || !_playerHand.contains(card)) return;

    // Comtesse rule
    if (_playerHand.any((c) => c.value == 7) &&
        _playerHand.any((c) => c.value == 5 || c.value == 6) &&
        card.value != 7) {
      setState(() => _status = 'Tu dois jouer la Comtesse !');
      return;
    }

    setState(() {
      _playerHand.remove(card);
      _discard.add(card);
      _playerProtected = false;
      _reveal = null;
      _applyEffect(card, isPlayer: true);
    });
  }

  void _applyEffect(LLCard card, {required bool isPlayer}) {
    final opponentProtected = isPlayer ? _aiProtected : _playerProtected;

    switch (card.value) {
      case 1: // Garde
        if (opponentProtected) {
          _status = 'Adversaire protégé';
          _endTurn(isPlayer);
          return;
        }
        if (isPlayer) {
          _status = 'Devine la carte de l’IA (2-8)';
          // Simplification : on demande via dialogue
          _showGuessDialog();
          return;
        } else {
          // IA devine au hasard
          final guess = 2 + _random.nextInt(7);
          if (_playerHand.isNotEmpty && _playerHand.first.value == guess) {
            _status = 'L’IA a deviné ta carte ($guess) ! Tu es éliminé.';
            _tokensAI++;
            _gameOver = true;
          } else {
            _status = 'L’IA a tenté $guess… raté';
            _endTurn(isPlayer);
          }
        }
        break;
      case 2: // Prêtre
        if (opponentProtected) {
          _status = 'Adversaire protégé';
        } else if (isPlayer && _aiHand.isNotEmpty) {
          _reveal = 'L’IA a : ${_aiHand.first.name} (${_aiHand.first.value})';
          _status = _reveal!;
        } else if (!isPlayer && _playerHand.isNotEmpty) {
          _status = 'L’IA regarde ta main…';
        }
        _endTurn(isPlayer);
        break;
      case 3: // Baron
        if (opponentProtected) {
          _status = 'Adversaire protégé';
          _endTurn(isPlayer);
          return;
        }
        final myVal = isPlayer
            ? (_playerHand.isNotEmpty ? _playerHand.first.value : 0)
            : (_aiHand.isNotEmpty ? _aiHand.first.value : 0);
        final oppVal = isPlayer
            ? (_aiHand.isNotEmpty ? _aiHand.first.value : 0)
            : (_playerHand.isNotEmpty ? _playerHand.first.value : 0);
        if (myVal > oppVal) {
          _status = isPlayer ? 'Tu gagnes le Baron ! L’IA est éliminée.' : 'L’IA gagne le Baron. Tu es éliminé.';
          if (isPlayer) { _tokensPlayer++; } else { _tokensAI++; }
          _gameOver = true;
        } else if (oppVal > myVal) {
          _status = isPlayer ? 'L’IA gagne le Baron. Tu es éliminé.' : 'Tu gagnes le Baron ! L’IA est éliminée.';
          if (isPlayer) { _tokensAI++; } else { _tokensPlayer++; }
          _gameOver = true;
        } else {
          _status = 'Égalité au Baron';
          _endTurn(isPlayer);
        }
        break;
      case 4: // Servante
        if (isPlayer) {
          _playerProtected = true;
          _status = 'Tu es protégé';
        } else {
          _aiProtected = true;
          _status = 'L’IA est protégée';
        }
        _endTurn(isPlayer);
        break;
      case 5: // Prince
        if (opponentProtected) {
          _status = 'Adversaire protégé';
          _endTurn(isPlayer);
          return;
        }
        if (isPlayer) {
          // L’IA défausse
          if (_aiHand.isNotEmpty) {
            final discarded = _aiHand.removeLast();
            _discard.add(discarded);
            if (discarded.value == 8) {
              _status = 'L’IA a défaussé la Princesse ! Tu gagnes.';
              _tokensPlayer++;
              _gameOver = true;
              return;
            }
          }
          if (_deck.isNotEmpty) _aiHand.add(_deck.removeLast());
          _status = 'L’IA a défaussé et repioché';
        } else {
          if (_playerHand.isNotEmpty) {
            final discarded = _playerHand.removeLast();
            _discard.add(discarded);
            if (discarded.value == 8) {
              _status = 'Tu as défaussé la Princesse… L’IA gagne.';
              _tokensAI++;
              _gameOver = true;
              return;
            }
          }
          if (_deck.isNotEmpty) _playerHand.add(_deck.removeLast());
          _status = 'Tu as défaussé et repioché';
        }
        _endTurn(isPlayer);
        break;
      case 6: // Roi
        if (opponentProtected) {
          _status = 'Adversaire protégé';
          _endTurn(isPlayer);
          return;
        }
        final temp = List<LLCard>.from(_playerHand);
        _playerHand = List.from(_aiHand);
        _aiHand = temp;
        _status = 'Mains échangées';
        _endTurn(isPlayer);
        break;
      case 7: // Comtesse
        _status = 'Comtesse jouée';
        _endTurn(isPlayer);
        break;
      case 8: // Princesse
        _status = isPlayer ? 'Tu as joué la Princesse… tu es éliminé.' : 'L’IA a joué la Princesse… elle est éliminée.';
        if (isPlayer) { _tokensAI++; } else { _tokensPlayer++; }
        _gameOver = true;
        break;
      default:
        _endTurn(isPlayer);
    }
  }

  void _showGuessDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF151B2A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Devine la carte de l’IA', style: GoogleFonts.cinzel(color: _gold, fontSize: 18)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(7, (i) {
                  final val = i + 2;
                  return ActionChip(
                    label: Text('$val', style: const TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: const Color(0xFF1E2A3A),
                    labelStyle: const TextStyle(color: Colors.white),
                    onPressed: () {
                      Navigator.pop(ctx);
                      setState(() {
                        if (_aiHand.isNotEmpty && _aiHand.first.value == val) {
                          _status = 'Bonne pioche ! L’IA avait $val. Tu gagnes la manche.';
                          _tokensPlayer++;
                          _gameOver = true;
                        } else {
                          _status = 'Raté… ce n’était pas $val';
                          _endTurn(true);
                        }
                      });
                    },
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

  void _endTurn(bool wasPlayer) {
    if (_gameOver) {
      setState(() {});
      return;
    }
    // Fin de deck → comparaison
    if (_deck.isEmpty) {
      final pVal = _playerHand.isNotEmpty ? _playerHand.first.value : 0;
      final aVal = _aiHand.isNotEmpty ? _aiHand.first.value : 0;
      if (pVal > aVal) {
        _status = 'Deck vide — tu as la plus haute carte ($pVal). Tu gagnes.';
        _tokensPlayer++;
      } else if (aVal > pVal) {
        _status = 'Deck vide — l’IA a la plus haute carte ($aVal). Elle gagne.';
        _tokensAI++;
      } else {
        _status = 'Deck vide — égalité';
      }
      _gameOver = true;
      setState(() {});
      return;
    }

    if (wasPlayer) {
      // Tour IA
      _playerTurn = false;
      _status = 'Tour de l’ordinateur…';
      setState(() {});
      Future.delayed(const Duration(milliseconds: 900), _aiTurn);
    } else {
      _playerTurn = true;
      if (_deck.isNotEmpty) _playerHand.add(_deck.removeLast());
      _status = 'À toi de jouer';
      setState(() {});
    }
  }

  void _aiTurn() {
    if (_gameOver) return;
    if (_deck.isNotEmpty) _aiHand.add(_deck.removeLast());

    // Règle Comtesse
    LLCard? toPlay;
    if (_aiHand.any((c) => c.value == 7) &&
        _aiHand.any((c) => c.value == 5 || c.value == 6)) {
      toPlay = _aiHand.firstWhere((c) => c.value == 7);
    } else {
      // Joue la carte la plus faible en priorité (simple)
      _aiHand.sort((a, b) => a.value.compareTo(b.value));
      toPlay = _aiHand.first;
    }

    setState(() {
      _aiHand.remove(toPlay);
      _discard.add(toPlay!);
      _aiProtected = false;
      _applyEffect(toPlay, isPlayer: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text('LOVE LETTER', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, letterSpacing: 1)),
        backgroundColor: const Color(0xFF10131D),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _newGame),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Tokens
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _tokenBadge('Toi', _tokensPlayer, true),
                  Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 13), textAlign: TextAlign.center),
                  _tokenBadge('IA', _tokensAI, false),
                ],
              ),
            ),
            // AI hand (face down)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_aiHand.length, (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _cardBack(),
                )),
              ),
            ),
            // Discard / last played
            Expanded(
              child: Center(
                child: _discard.isEmpty
                    ? Text('Défausse vide', style: TextStyle(color: Colors.white24))
                    : _buildCard(_discard.last, large: true),
              ),
            ),
            if (_reveal != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_reveal!, style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
              ),
            // Player hand
            Container(
              height: 160,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0F1420), Color(0xFF0A0D14)],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _playerHand.map((c) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: GestureDetector(
                      onTap: _playerTurn && !_gameOver ? () => _play(c) : null,
                      child: _buildCard(c),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (_gameOver)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: FilledButton(
                  onPressed: _newRound,
                  style: FilledButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: const Text('MANCHE SUIVANTE', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tokenBadge(String label, int count, bool me) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: me ? _gold.withOpacity(0.15) : const Color(0xFF1A2030),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: me ? _gold.withOpacity(0.5) : Colors.white12),
      ),
      child: Text('$label : $count', style: TextStyle(color: me ? _gold : Colors.white70, fontWeight: FontWeight.bold)),
    );
  }

  Widget _cardBack() {
    return Container(
      width: 64,
      height: 96,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A1A4A), Color(0xFF1A0A2E)],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _gold.withOpacity(0.4), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 8, offset: const Offset(2, 3))],
      ),
      child: Center(child: Icon(Icons.favorite, color: _gold.withOpacity(0.6), size: 28)),
    );
  }

  Widget _buildCard(LLCard card, {bool large = false}) {
    final w = large ? 100.0 : 72.0;
    final h = large ? 150.0 : 108.0;
    final colors = {
      1: [const Color(0xFF455A64), const Color(0xFF263238)],
      2: [const Color(0xFF5C6BC0), const Color(0xFF283593)],
      3: [const Color(0xFF00897B), const Color(0xFF004D40)],
      4: [const Color(0xFF7E57C2), const Color(0xFF4527A0)],
      5: [const Color(0xFF029688), const Color(0xFF00695C)],
      6: [const Color(0xFFD4A017), const Color(0xFF8B6914)],
      7: [const Color(0xFFEC407A), const Color(0xFFAD1457)],
      8: [const Color(0xFFFFD700), const Color(0xFFB8860B)],
    };
    final grad = colors[card.value] ?? [Colors.grey, Colors.black];

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: grad),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24, width: 1.5),
        boxShadow: [
          BoxShadow(color: grad[0].withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4)),
          const BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(2, 3)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${card.value}', style: TextStyle(color: Colors.white, fontSize: large ? 32 : 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(card.name, style: TextStyle(color: Colors.white, fontSize: large ? 14 : 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          if (large) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(card.effect, style: const TextStyle(color: Colors.white70, fontSize: 10), textAlign: TextAlign.center, maxLines: 3),
            ),
          ],
        ],
      ),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Quarto — 16 pièces uniques (4 attributs binaires). Aligner 4 pièces partageant un attribut.

class QuartoPiece {
  final bool tall;   // grand / petit
  final bool dark;   // foncé / clair
  final bool round;  // rond / carré
  final bool solid;  // plein / creux
  const QuartoPiece(this.tall, this.dark, this.round, this.solid);

  bool sharesAttributeWith(List<QuartoPiece> line) {
    if (line.length != 4) return false;
    bool all(bool Function(QuartoPiece) f) => line.every(f);
    return all((p) => p.tall) || all((p) => !p.tall) ||
        all((p) => p.dark) || all((p) => !p.dark) ||
        all((p) => p.round) || all((p) => !p.round) ||
        all((p) => p.solid) || all((p) => !p.solid);
  }
}

class QuartoScreen extends StatefulWidget {
  const QuartoScreen({super.key});
  @override
  State<QuartoScreen> createState() => _QuartoScreenState();
}

class _QuartoScreenState extends State<QuartoScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();

  late List<QuartoPiece?> _board; // 16 cases
  late List<QuartoPiece> _remaining;
  QuartoPiece? _selectedPiece; // pièce donnée par l’adversaire
  bool _playerTurn = true; // true = joueur place, false = joueur choisit pour l’IA
  bool _gameOver = false;
  String _status = 'Choisis une pièce pour l’adversaire';

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    _board = List.filled(16, null);
    _remaining = [];
    for (var t = 0; t < 2; t++) {
      for (var d = 0; d < 2; d++) {
        for (var r = 0; r < 2; r++) {
          for (var s = 0; s < 2; s++) {
            _remaining.add(QuartoPiece(t == 1, d == 1, r == 1, s == 1));
          }
        }
      }
    }
    _remaining.shuffle(_random);
    _selectedPiece = null;
    _playerTurn = true;
    _gameOver = false;
    _status = 'Choisis une pièce à donner à l’ordinateur';
    setState(() {});
  }

  bool _checkWin() {
    final lines = <List<int>>[];
    // rows
    for (var r = 0; r < 4; r++) {
      lines.add([r * 4, r * 4 + 1, r * 4 + 2, r * 4 + 3]);
    }
    // cols
    for (var c = 0; c < 4; c++) {
      lines.add([c, c + 4, c + 8, c + 12]);
    }
    // diags
    lines.add([0, 5, 10, 15]);
    lines.add([3, 6, 9, 12]);

    for (final line in lines) {
      final pieces = line.map((i) => _board[i]).whereType<QuartoPiece>().toList();
      if (pieces.length == 4 && pieces[0].sharesAttributeWith(pieces)) {
        return true;
      }
    }
    return false;
  }

  void _givePiece(QuartoPiece piece) {
    if (_gameOver || _selectedPiece != null) return;
    setState(() {
      _remaining.remove(piece);
      _selectedPiece = piece;
      _status = 'Place la pièce sur le plateau';
      // L’IA place ensuite
      Future.delayed(const Duration(milliseconds: 600), _aiPlace);
    });
  }

  void _aiPlace() {
    if (_selectedPiece == null || _gameOver) return;
    // Place au hasard sur une case vide
    final empties = <int>[];
    for (var i = 0; i < 16; i++) {
      if (_board[i] == null) empties.add(i);
    }
    if (empties.isEmpty) {
      setState(() {
        _gameOver = true;
        _status = 'Match nul';
      });
      return;
    }
    final idx = empties[_random.nextInt(empties.length)];
    setState(() {
      _board[idx] = _selectedPiece;
      _selectedPiece = null;
      if (_checkWin()) {
        _gameOver = true;
        _status = 'L’ordinateur a gagné !';
        return;
      }
      if (_remaining.isEmpty) {
        _gameOver = true;
        _status = 'Match nul';
        return;
      }
      // L’IA choisit une pièce pour le joueur
      final give = _remaining[_random.nextInt(_remaining.length)];
      _remaining.remove(give);
      _selectedPiece = give;
      _status = 'Place la pièce que l’ordinateur t’a donnée';
      _playerTurn = true;
    });
  }

  void _playerPlace(int index) {
    if (_gameOver || _selectedPiece == null || _board[index] != null) return;
    setState(() {
      _board[index] = _selectedPiece;
      _selectedPiece = null;
      if (_checkWin()) {
        _gameOver = true;
        _status = 'Tu as gagné !';
        return;
      }
      if (_remaining.isEmpty) {
        _gameOver = true;
        _status = 'Match nul';
        return;
      }
      _status = 'Choisis une pièce à donner à l’ordinateur';
      _playerTurn = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('QUARTO', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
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
              child: Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 14), textAlign: TextAlign.center),
            ),
            // Plateau 4x4
            Expanded(
              flex: 3,
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: 16,
                itemBuilder: (context, i) {
                  final piece = _board[i];
                  return GestureDetector(
                    onTap: () => _playerPlace(i),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A2030),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: piece == null ? null : _buildPiece(piece, size: 28),
                    ),
                  );
                },
              ),
            ),
            // Pièce sélectionnée
            if (_selectedPiece != null)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _gold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _gold.withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Pièce à placer : ', style: TextStyle(color: Colors.white70)),
                    _buildPiece(_selectedPiece!, size: 32),
                  ],
                ),
              ),
            // Pièces restantes (pour donner)
            if (_selectedPiece == null && !_gameOver)
              Expanded(
                flex: 2,
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: _remaining.length,
                  itemBuilder: (context, i) {
                    final p = _remaining[i];
                    return GestureDetector(
                      onTap: () => _givePiece(p),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A2030),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: _buildPiece(p, size: 18),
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

  Widget _buildPiece(QuartoPiece p, {double size = 24}) {
    final color = p.dark ? const Color(0xFF5D4037) : const Color(0xFFD7CCC8);
    final borderColor = p.dark ? Colors.brown.shade900 : Colors.brown.shade200;
    return Center(
      child: Container(
        width: p.tall ? size : size * 0.7,
        height: p.tall ? size : size * 0.7,
        decoration: BoxDecoration(
          color: p.solid ? color : Colors.transparent,
          shape: p.round ? BoxShape.circle : BoxShape.rectangle,
          border: Border.all(color: borderColor, width: 2.5),
          borderRadius: p.round ? null : BorderRadius.circular(4),
        ),
      ),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';

class MiniGameScreen extends StatefulWidget {
  final String game;
  const MiniGameScreen({super.key, required this.game});
  @override
  State<MiniGameScreen> createState() => _MiniGameScreenState();
}

class _MiniGameScreenState extends State<MiniGameScreen> {
  static const gold = Color(0xFFFFD783);
  final Random _random = Random();
  List<List<int>> _board = List.generate(6, (_) => List.filled(7, 0));
  int _turn = 1;
  String _status = 'À toi de jouer — rouge commence.';
  bool _finished = false;
  late List<int> _secret;
  final List<List<int>> _guesses = [];
  final TextEditingController _guess = TextEditingController();
  List<int> _dice = [1, 2, 3, 4, 5];
  List<bool> _held = List.filled(5, false);
  int _rolls = 0;
  int _round = 0;
  final Map<String, int> _yahtzeeScores = {};
  static const List<String> _yahtzeeCategories = [
    'As', 'Deux', 'Trois', 'Quatre', 'Cinq', 'Six',
    'Brelan', 'Carré', 'Full', 'Petite suite', 'Grande suite', 'Yahtzee', 'Chance'
  ];

  bool get _mastermind => widget.game == 'MASTERMIND';
  bool get _yahtzee => widget.game == 'YAHTZEE';

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  @override
  void dispose() { _guess.dispose(); super.dispose(); }

  void _newGame() {
    setState(() {
      _board = List.generate(6, (_) => List.filled(7, 0));
      _turn = 1; _finished = false;
      _status = 'À toi de jouer — rouge commence.';
      _secret = List.generate(4, (_) => _random.nextInt(6) + 1);
      _guesses.clear(); _guess.clear();
      _dice = List.generate(5, (_) => _random.nextInt(6) + 1);
      _held = List.filled(5, false); _rolls = 0; _round = 0; _yahtzeeScores.clear();
    });
  }

  void _drop(int col) {
    if (_finished) return;
    final row = List.generate(6, (i) => 5 - i).firstWhere((r) => _board[r][col] == 0, orElse: () => -1);
    if (row < 0) return;
    setState(() {
      _board[row][col] = _turn;
      if (_hasWon(row, col, _turn)) { _finished = true; _status = _turn == 1 ? 'Victoire rouge !' : 'Victoire jaune !'; }
      else if (_board.every((r) => r.every((v) => v != 0))) { _finished = true; _status = 'Match nul !'; }
      else { _turn = 3 - _turn; _status = _turn == 1 ? 'À rouge de jouer.' : 'À jaune de jouer.'; }
    });
  }

  bool _hasWon(int row, int col, int player) {
    for (final d in [[0,1],[1,0],[1,1],[1,-1]]) {
      var count = 1;
      for (final sign in [-1,1]) { var r=row+d[0]*sign, c=col+d[1]*sign; while(r>=0&&r<6&&c>=0&&c<7&&_board[r][c]==player){count++;r+=d[0]*sign;c+=d[1]*sign;} }
      if (count >= 4) return true;
    }
    return false;
  }

  void _submitCode() {
    if (_finished) return;
    final text = _guess.text.trim();
    if (!RegExp(r'^[1-6]{4}$').hasMatch(text)) { setState(() => _status = 'Entre exactement 4 chiffres de 1 à 6.'); return; }
    final guess = text.split('').map(int.parse).toList();
    var exact = 0; final secretRest = <int>[]; final guessRest = <int>[];
    for (var i=0;i<4;i++) { if (guess[i] == _secret[i]) { exact++; } else { secretRest.add(_secret[i]); guessRest.add(guess[i]); } }
    var misplaced = 0;
    for (final n in guessRest) { final i = secretRest.indexOf(n); if (i >= 0) { misplaced++; secretRest.removeAt(i); } }
    setState(() {
      _guesses.add(guess); _guess.clear();
      if (exact == 4) { _finished = true; _status = 'Bravo ! Code trouvé en ${_guesses.length} essais.'; }
      else if (_guesses.length >= 10) { _finished = true; _status = 'Partie terminée. Le code était ${_secret.join()}. '; }
      else { _status = '$exact bien placé(s), $misplaced présent(s) mais mal placé(s).'; }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.game, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF10131D)),
    backgroundColor: const Color(0xFF0A0D14),
    body: SafeArea(child: _mastermind ? _buildMastermind() : _yahtzee ? _buildYahtzee() : _buildConnect4()),
  );

  void _rollDice() {
    if (_rolls >= 3 || _round >= 13) return;
    setState(() {
      for (var i = 0; i < 5; i++) { if (!_held[i]) _dice[i] = _random.nextInt(6) + 1; }
      _rolls++;
      _status = _rolls == 3 ? 'Dernier lancer effectué. Choisis une catégorie.' : 'Lancer $_rolls sur 3 — garde les dés que tu veux.';
    });
  }

  int _scoreYahtzee(String category) {
    final counts = List<int>.filled(7, 0);
    for (final d in _dice) { counts[d]++; }
    final sum = _dice.fold<int>(0, (a, b) => a + b);
    final sorted = _dice.toSet().toList()..sort();
    switch (category) {
      case 'As': return counts[1];
      case 'Deux': return counts[2] * 2;
      case 'Trois': return counts[3] * 3;
      case 'Quatre': return counts[4] * 4;
      case 'Cinq': return counts[5] * 5;
      case 'Six': return counts[6] * 6;
      case 'Brelan': return counts.any((n) => n >= 3) ? sum : 0;
      case 'Carré': return counts.any((n) => n >= 4) ? sum : 0;
      case 'Full': return (counts.contains(3) && counts.contains(2)) ? 25 : 0;
      case 'Petite suite': return _hasRun(sorted, 4) ? 30 : 0;
      case 'Grande suite': return _hasRun(sorted, 5) ? 40 : 0;
      case 'Yahtzee': return counts.contains(5) ? 50 : 0;
      case 'Chance': return sum;
      default: return 0;
    }
  }

  bool _hasRun(List<int> values, int length) {
    var run = 1;
    for (var i = 1; i < values.length; i++) {
      if (values[i] == values[i - 1] + 1) { run++; if (run >= length) return true; } else { run = 1; }
    }
    return false;
  }

  void _takeYahtzeeScore(String category) {
    if (_rolls == 0 || _yahtzeeScores.containsKey(category) || _round >= 13) return;
    setState(() {
      _yahtzeeScores[category] = _scoreYahtzee(category);
      _round++; _rolls = 0; _held = List.filled(5, false);
      if (_round == 13) { _status = 'Partie terminée ! Total : $_yahtzeeTotal points.'; }
      else { _dice = List.generate(5, (_) => _random.nextInt(6) + 1); _status = 'Manche $_round sur 13 terminée. Lance les dés !'; }
    });
  }

  int get _yahtzeeTotal => _yahtzeeScores.values.fold<int>(0, (a, b) => a + b) +
      ((_yahtzeeCategories.take(6).fold<int>(0, (a, c) => a + (_yahtzeeScores[c] ?? 0)) >= 63) ? 35 : 0);

  Widget _buildYahtzee() => Column(children: [
    const SizedBox(height: 12),
    Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)),
    const SizedBox(height: 6),
    Text('Manche ${_round + 1 > 13 ? 13 : _round + 1} / 13  •  Score : $_yahtzeeTotal', style: const TextStyle(color: Colors.white70)),
    const SizedBox(height: 14),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => GestureDetector(
      onTap: () { if (_rolls > 0 && _rolls < 3 && _round < 13) setState(() => _held[i] = !_held[i]); },
      child: Container(width: 52, height: 58, margin: const EdgeInsets.all(4), decoration: BoxDecoration(
        color: _held[i] ? gold : const Color(0xFFEEF1F6), borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _held[i] ? Colors.white : Colors.white24, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 5, offset: Offset(1, 3))]),
        child: Center(child: Text('${_dice[i]}', style: TextStyle(color: _held[i] ? Colors.black : const Color(0xFF182033), fontSize: 30, fontWeight: FontWeight.w900))),
      ),
    ))),
    const Text('Touche un dé pour le garder entre les lancers.', style: TextStyle(color: Colors.white54, fontSize: 11)),
    const SizedBox(height: 10),
    FilledButton.icon(onPressed: _rolls < 3 && _round < 13 ? _rollDice : null, icon: const Icon(Icons.casino), label: Text('LANCER LES DÉS (${3 - _rolls} restant(s))'), style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black)),
    const SizedBox(height: 10),
    Expanded(child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 18), itemCount: _yahtzeeCategories.length,
      itemBuilder: (_, i) {
        final category = _yahtzeeCategories[i]; final used = _yahtzeeScores.containsKey(category);
        return Card(color: const Color(0xFF171D2A), child: ListTile(dense: true,
          title: Text(category, style: const TextStyle(color: Colors.white)),
          trailing: used ? Text('${_yahtzeeScores[category]} pts', style: const TextStyle(color: gold, fontWeight: FontWeight.bold))
            : TextButton(onPressed: _rolls > 0 && _round < 13 ? () => _takeYahtzeeScore(category) : null,
              child: Text(_rolls > 0 ? '${_scoreYahtzee(category)} pts' : '—', style: const TextStyle(color: gold))),
        ));
      },
    )),
    Padding(padding: const EdgeInsets.only(bottom: 12), child: TextButton(onPressed: _newGame, child: const Text('NOUVELLE PARTIE', style: TextStyle(color: gold)))),
  ]);

  Widget _buildConnect4() => Column(children: [
    const SizedBox(height: 12), Text(_status, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
    const Padding(padding: EdgeInsets.all(12), child: Text('Aligne 4 jetons horizontalement, verticalement ou en diagonale.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60))),
    Expanded(child: Center(child: _connectBoard())),
    Padding(padding: const EdgeInsets.all(16), child: FilledButton.icon(onPressed: _newGame, icon: const Icon(Icons.refresh), label: const Text('NOUVELLE PARTIE'), style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: Colors.black))),
  ]);

  Widget _connectBoard() => AspectRatio(
    aspectRatio: 7 / 6,
    child: Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(color: const Color(0xFF174A91), borderRadius: BorderRadius.circular(18)),
      child: Column(children: List.generate(6, (r) => Expanded(
        child: Row(children: List.generate(7, (c) => Expanded(
          child: GestureDetector(
            onTap: () => _drop(c),
            child: Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _board[r][c] == 1 ? const Color(0xFFE84945) : _board[r][c] == 2 ? const Color(0xFFFFD34E) : const Color(0xFF091A36),
                boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 3, offset: Offset(1, 2))],
              ),
            ),
          ),
        ))),
      ))),
    ),
  );

  Widget _buildMastermind() => Column(children: [
    const SizedBox(height: 10),
    const Text('Trouve le code secret de 4 chiffres (1 à 6).', style: TextStyle(color: Colors.white70)),
    Padding(
      padding: const EdgeInsets.all(12),
      child: Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
    ),
    Expanded(
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: _guesses.length,
        itemBuilder: (_, i) {
          final g = _guesses[_guesses.length - 1 - i];
          return Card(
            color: const Color(0xFF171D2A),
            child: ListTile(
              leading: Text('#${_guesses.length - i}', style: const TextStyle(color: Colors.white54)),
              title: Text(g.join('  •  '), style: const TextStyle(color: Colors.white, fontSize: 19, letterSpacing: 2)),
              subtitle: Text(_feedback(g), style: const TextStyle(color: gold)),
            ),
          );
        },
      ),
    ),
    if (!_finished)
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: _guess,
              keyboardType: TextInputType.number,
              maxLength: 4,
              style: const TextStyle(color: Colors.white, letterSpacing: 8, fontSize: 22),
              decoration: const InputDecoration(
                counterText: '', hintText: '1234', hintStyle: TextStyle(color: Colors.white24),
                filled: true, fillColor: Color(0xFF171D2A), border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(onPressed: _submitCode, child: const Text('ESSAYER')),
        ]),
      ),
    Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextButton(onPressed: _newGame, child: const Text('NOUVELLE PARTIE', style: TextStyle(color: gold))),
    ),
  ]);

  String _feedback(List<int> g) {
    var exact=0; final a=<int>[]; final b=<int>[];
    for(var i=0;i<4;i++){if(g[i]==_secret[i]) exact++; else {a.add(g[i]);b.add(_secret[i]);}}
    var misplaced=0; for(final n in a){final i=b.indexOf(n);if(i>=0){misplaced++;b.removeAt(i);}}
    return '$exact bien placé(s) • $misplaced mal placé(s)';
  }
}

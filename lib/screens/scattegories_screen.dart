import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/scattegories_data.dart';

class ScattegoriesScreen extends StatefulWidget {
  const ScattegoriesScreen({super.key});

  @override
  State<ScattegoriesScreen> createState() => _ScattegoriesScreenState();
}

class _ScattegoriesScreenState extends State<ScattegoriesScreen>
    with TickerProviderStateMixin {
  static const _gold = Color(0xFFFFD783);
  static const _bg = Color(0xFF0A0D14);
  static const _cardBg = Color(0xFF121820);
  static const _letters = 'ABCDEFGHIJKLMNOPRSTUV';

  final _random = Random();

  // Configuration
  int _playerCount = 1;
  int _timerSeconds = 90;
  int _totalRounds = 5;

  // État de partie
  bool _setupDone = false;
  late ScattegoriesCard _currentCard;
  late String _letter;
  int _round = 1;
  int _currentPlayer = 0;
  bool _timerRunning = false;
  int _remaining = 90;
  Timer? _timer;
  bool _answersLocked = false;
  bool _showResults = false;

  // Joueurs
  final List<String> _playerNames = ['Joueur 1', 'Joueur 2', 'Joueur 3', 'Joueur 4'];
  final List<int> _scores = [0, 0, 0, 0];
  late List<List<TextEditingController>> _allAnswers;
  final List<Map<String, dynamic>> _history = [];

  late AnimationController _dieController;
  late AnimationController _cardController;

  @override
  void initState() {
    super.initState();
    _dieController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _cardController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _currentCard = scattegoriesCards[_random.nextInt(scattegoriesCards.length)];
    _letter = _letters[_random.nextInt(_letters.length)];
    _initControllers();
  }

  void _initControllers() {
    _allAnswers = List.generate(4, (_) =>
        List.generate(12, (_) => TextEditingController()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _dieController.dispose();
    _cardController.dispose();
    for (final list in _allAnswers) {
      for (final c in list) {
        c.dispose();
      }
    }
    super.dispose();
  }

  void _startRound() {
    setState(() {
      _currentCard = scattegoriesCards[_random.nextInt(scattegoriesCards.length)];
      var next = _letter;
      while (next == _letter) {
        next = _letters[_random.nextInt(_letters.length)];
      }
      _letter = next;
      _answersLocked = false;
      _showResults = false;
      _remaining = _timerSeconds;
      _timerRunning = false;
      for (final list in _allAnswers) {
        for (final c in list) {
          c.clear();
        }
      }
    });
    _dieController.forward(from: 0);
    _cardController.forward(from: 0);
  }

  void _startTimer() {
    if (_timerRunning || _answersLocked) return;
    setState(() => _timerRunning = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        setState(() {
          _remaining = 0;
          _timerRunning = false;
          _answersLocked = true;
        });
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _lockAnswers() {
    _timer?.cancel();
    setState(() {
      _timerRunning = false;
      _answersLocked = true;
    });
  }

  void _scoreCurrentPlayer() {
    if (!_answersLocked) return;
    final answers = _allAnswers[_currentPlayer];
    int points = 0;
    final valid = <String>[];

    for (var i = 0; i < 12; i++) {
      final text = answers[i].text.trim();
      if (text.isEmpty) continue;
      final upper = text.toUpperCase();
      if (upper.startsWith(_letter)) {
        // Vérifie unicité parmi les joueurs déjà scorés de la manche
        bool unique = true;
        for (var p = 0; p < _playerCount; p++) {
          if (p == _currentPlayer) continue;
          final other = _allAnswers[p][i].text.trim().toUpperCase();
          if (other == upper) {
            unique = false;
            break;
          }
        }
        if (unique) {
          points++;
          valid.add(text);
        }
      }
    }

    setState(() {
      _scores[_currentPlayer] += points;
      _history.add({
        'round': _round,
        'player': _playerNames[_currentPlayer],
        'letter': _letter,
        'points': points,
        'card': _currentCard.id,
      });
    });
  }

  void _nextPlayerOrRound() {
    _scoreCurrentPlayer();

    if (_currentPlayer + 1 < _playerCount) {
      setState(() {
        _currentPlayer++;
        _answersLocked = false;
        _showResults = false;
        _remaining = _timerSeconds;
        _timerRunning = false;
      });
    } else {
      // Fin de manche
      if (_round >= _totalRounds) {
        setState(() => _showResults = true);
      } else {
        setState(() {
          _round++;
          _currentPlayer = 0;
        });
        _startRound();
      }
    }
  }

  void _newGame() {
    _timer?.cancel();
    setState(() {
      _setupDone = false;
      _round = 1;
      _currentPlayer = 0;
      _scores.fillRange(0, 4, 0);
      _history.clear();
      _answersLocked = false;
      _showResults = false;
      _timerRunning = false;
      for (final list in _allAnswers) {
        for (final c in list) {
          c.clear();
        }
      }
    });
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text('SCATTEGORIES',
            style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: const Color(0xFF10131D),
        actions: [
          if (_setupDone)
            IconButton(
              icon: const Icon(Icons.refresh, color: _gold),
              onPressed: _newGame,
              tooltip: 'Nouvelle partie',
            ),
        ],
      ),
      body: SafeArea(
        child: !_setupDone
            ? _buildSetup()
            : _showResults
                ? _buildFinalResults()
                : _buildPlay(),
      ),
    );
  }

  Widget _buildSetup() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Configuration', style: GoogleFonts.cinzel(color: _gold, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _sectionTitle('Nombre de joueurs'),
          Row(
            children: List.generate(4, (i) {
              final n = i + 1;
              final selected = _playerCount == n;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text('$n'),
                    selected: selected,
                    selectedColor: _gold,
                    labelStyle: TextStyle(color: selected ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                    onSelected: (_) => setState(() => _playerCount = n),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Noms des joueurs'),
          ...List.generate(_playerCount, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                controller: TextEditingController(text: _playerNames[i]),
                onChanged: (v) => _playerNames[i] = v.isEmpty ? 'Joueur ${i + 1}' : v,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: _cardBg,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  prefixIcon: Icon(Icons.person, color: _gold.withOpacity(0.7)),
                  hintText: 'Nom du joueur ${i + 1}',
                  hintStyle: const TextStyle(color: Colors.white38),
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          _sectionTitle('Durée du chronomètre'),
          Row(
            children: [
              Expanded(child: _timerChip(60)),
              Expanded(child: _timerChip(90)),
              Expanded(child: _timerChip(120)),
              Expanded(child: _timerChip(180)),
            ],
          ),
          const SizedBox(height: 12),
          _sectionTitle('Nombre de manches'),
          Row(
            children: [
              Expanded(child: _roundChip(3)),
              Expanded(child: _roundChip(5)),
              Expanded(child: _roundChip(7)),
              Expanded(child: _roundChip(10)),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () {
              setState(() {
                _setupDone = true;
                _startRound();
              });
            },
            style: FilledButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('COMMENCER LA PARTIE', style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(height: 12),
          Text(
            '16 cartes • 12 catégories par carte • 192 catégories\nRéponses uniques seulement • Chronomètre • Multi-joueurs local',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _timerChip(int sec) {
    final selected = _timerSeconds == sec;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: ChoiceChip(
        label: Text('${sec}s'),
        selected: selected,
        selectedColor: _gold,
        labelStyle: TextStyle(color: selected ? Colors.black : Colors.white, fontSize: 13),
        onSelected: (_) => setState(() => _timerSeconds = sec),
      ),
    );
  }

  Widget _roundChip(int n) {
    final selected = _totalRounds == n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: ChoiceChip(
        label: Text('$n'),
        selected: selected,
        selectedColor: _gold,
        labelStyle: TextStyle(color: selected ? Colors.black : Colors.white, fontSize: 13),
        onSelected: (_) => setState(() => _totalRounds = n),
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(color: Colors.white70, fontSize: 13, letterSpacing: 0.5)),
      );

  Widget _buildPlay() {
    final isMyTurn = true; // local pass-and-play
    return Column(
      children: [
        // Header stats
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              _statBox('MANCHE', '$_round / $_totalRounds'),
              const SizedBox(width: 8),
              _statBox('JOUEUR', _playerNames[_currentPlayer]),
              const SizedBox(width: 8),
              _statBox('POINTS', '${_scores[_currentPlayer]}'),
            ],
          ),
        ),
        // Letter + timer
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [const Color(0xFF1A1520), const Color(0xFF121820)]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _gold.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              // Dé / Lettre
              ScaleTransition(
                scale: Tween(begin: 0.6, end: 1.0).animate(CurvedAnimation(parent: _dieController, curve: Curves.elasticOut)),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: _gold,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: _gold.withOpacity(0.4), blurRadius: 12)],
                  ),
                  child: Center(
                    child: Text(_letter, style: GoogleFonts.cinzel(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.black)),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Carte ${_currentCard.id} / 16', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      _answersLocked ? 'Réponses verrouillées' : (_timerRunning ? 'Écris tes réponses !' : 'Lance le chrono quand tu es prêt'),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
              // Timer
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: _remaining <= 10 ? Colors.red.shade900 : const Color(0xFF1E2A3A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${(_remaining ~/ 60).toString().padLeft(1, '0')}:${(_remaining % 60).toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: _remaining <= 10 ? Colors.red.shade200 : _gold,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Categories + answers
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            itemCount: 12,
            itemBuilder: (context, index) {
              final cat = _currentCard.categories[index];
              final ctrl = _allAnswers[_currentPlayer][index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 130,
                      child: Text(cat,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        enabled: !_answersLocked,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: '$_letter...',
                          hintStyle: const TextStyle(color: Colors.white24),
                          filled: true,
                          fillColor: const Color(0xFF171D2A),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        // Actions
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          child: Row(
            children: [
              if (!_timerRunning && !_answersLocked)
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _startTimer,
                    icon: const Icon(Icons.timer),
                    label: const Text('LANCER LE CHRONO'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              if (_timerRunning && !_answersLocked) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _lockAnswers,
                    style: OutlinedButton.styleFrom(foregroundColor: _gold, side: BorderSide(color: _gold.withOpacity(0.6))),
                    child: const Text('TERMINER'),
                  ),
                ),
              ],
              if (_answersLocked) ...[
                Expanded(
                  child: FilledButton(
                    onPressed: _nextPlayerOrRound,
                    style: FilledButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      _currentPlayer + 1 < _playerCount
                          ? 'JOUEUR SUIVANT'
                          : (_round >= _totalRounds ? 'VOIR LES RÉSULTATS' : 'MANCHE SUIVANTE'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFinalResults() {
    final ranking = List.generate(_playerCount, (i) => i)
      ..sort((a, b) => _scores[b].compareTo(_scores[a]));

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text('Classement final', style: GoogleFonts.cinzel(color: _gold, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ...ranking.asMap().entries.map((e) {
            final rank = e.key + 1;
            final idx = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: rank == 1 ? _gold.withOpacity(0.15) : _cardBg,
                borderRadius: BorderRadius.circular(12),
                border: rank == 1 ? Border.all(color: _gold.withOpacity(0.5)) : null,
              ),
              child: Row(
                children: [
                  Text('#$rank', style: TextStyle(color: _gold, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 14),
                  Expanded(child: Text(_playerNames[idx], style: const TextStyle(color: Colors.white, fontSize: 16))),
                  Text('${_scores[idx]} pts', style: TextStyle(color: _gold, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }),
          const Spacer(),
          FilledButton(
            onPressed: _newGame,
            style: FilledButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            ),
            child: const Text('NOUVELLE PARTIE'),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(color: const Color(0xFF171D2A), borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(color: _gold, fontSize: 15, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Just One — version simplifiée solo / local
/// Un joueur voit le mot mystère, les autres donnent un indice d’un seul mot.
/// Les indices identiques sont annulés. Le joueur actif doit deviner.

class JustOneScreen extends StatefulWidget {
  const JustOneScreen({super.key});
  @override
  State<JustOneScreen> createState() => _JustOneScreenState();
}

class _JustOneScreenState extends State<JustOneScreen> {
  static const _gold = Color(0xFFFFD783);
  static const _bg = Color(0xFF0A0D14);
  final _random = Random();

  static const _words = [
    'Éléphant', 'Montagne', 'Guitare', 'Pirate', 'Chocolat', 'Fusée', 'Bibliothèque',
    ' cascade', 'Dragon', 'Parapluie', 'Volcan', 'Robot', 'Citrouille', 'Phare',
    'Dinosaure', 'Ballon', 'Château', 'Tortue', 'Arc-en-ciel', 'Sandwich',
    'Astronaute', 'Cactus', 'Moustache', 'Trampoline', 'Licorne', 'Banane',
    'Hélicoptère', 'Pingouin', 'Champignon', 'Caméra', 'Boussole', 'Feu d’artifice',
  ];

  late String _mystery;
  final List<TextEditingController> _clueControllers = List.generate(4, (_) => TextEditingController());
  final List<String> _playerNames = ['Joueur 1', 'Joueur 2', 'Joueur 3', 'Joueur 4'];
  int _clueGivers = 3;
  int _round = 1;
  int _score = 0;
  bool _cluesSubmitted = false;
  bool _guessed = false;
  bool _correct = false;
  String _guess = '';
  List<String> _validClues = [];
  List<String> _cancelled = [];

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  @override
  void dispose() {
    for (final c in _clueControllers) c.dispose();
    super.dispose();
  }

  void _newRound() {
    _mystery = _words[_random.nextInt(_words.length)];
    for (final c in _clueControllers) c.clear();
    _cluesSubmitted = false;
    _guessed = false;
    _correct = false;
    _guess = '';
    _validClues = [];
    _cancelled = [];
    setState(() {});
  }

  void _newGame() {
    _round = 1;
    _score = 0;
    _newRound();
  }

  void _submitClues() {
    final raw = <String>[];
    for (var i = 0; i < _clueGivers; i++) {
      final t = _clueControllers[i].text.trim();
      if (t.isNotEmpty) raw.add(t.toLowerCase());
    }
    // Annuler les doublons
    final counts = <String, int>{};
    for (final w in raw) counts[w] = (counts[w] ?? 0) + 1;
    _validClues = [];
    _cancelled = [];
    for (final e in counts.entries) {
      if (e.value == 1) {
        _validClues.add(e.key);
      } else {
        _cancelled.add(e.key);
      }
    }
    setState(() => _cluesSubmitted = true);
  }

  void _checkGuess() {
    final g = _guess.trim().toLowerCase();
    final target = _mystery.toLowerCase();
    setState(() {
      _guessed = true;
      _correct = g == target;
      if (_correct) _score++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text('JUST ONE', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _newGame),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Score
              Row(
                children: [
                  _chip('Manche', '$_round'),
                  const SizedBox(width: 10),
                  _chip('Score', '$_score'),
                ],
              ),
              const SizedBox(height: 20),

              if (!_cluesSubmitted) ...[
                // Phase indices
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF1A1528), Color(0xFF121820)]),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _gold.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Text('Mot mystère (à cacher)', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      const SizedBox(height: 8),
                      Text(_mystery, style: GoogleFonts.cinzel(color: _gold, fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Les autres joueurs donnent un indice d’UN SEUL mot.', style: TextStyle(color: Colors.white60, fontSize: 12), textAlign: TextAlign.center),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text('Nombre de donneurs d’indices', style: TextStyle(color: Colors.white54, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [2, 3, 4].map((n) {
                    final sel = _clueGivers == n;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$n'),
                        selected: sel,
                        selectedColor: _gold,
                        labelStyle: TextStyle(color: sel ? Colors.black : Colors.white),
                        onSelected: (_) => setState(() => _clueGivers = n),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ...List.generate(_clueGivers, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: _clueControllers[i],
                      style: const TextStyle(color: Colors.white),
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Indice joueur ${i + 1} (un seul mot)',
                        labelStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: const Color(0xFF171D2A),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _submitClues,
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: const Text('VALIDER LES INDICES', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ] else if (!_guessed) ...[
                // Phase devinette
                Text('Indices valides', style: GoogleFonts.cinzel(color: _gold, fontSize: 18)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _validClues.map((c) => Chip(
                    label: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: const Color(0xFF1E3A2F),
                    labelStyle: const TextStyle(color: Color(0xFF81C784)),
                  )).toList(),
                ),
                if (_cancelled.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('Indices annulés (doublons)', style: TextStyle(color: Colors.white54, fontSize: 13)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: _cancelled.map((c) => Chip(
                      label: Text(c, style: const TextStyle(decoration: TextDecoration.lineThrough)),
                      backgroundColor: const Color(0xFF3A1E1E),
                      labelStyle: const TextStyle(color: Colors.redAccent),
                    )).toList(),
                  ),
                ],
                const SizedBox(height: 24),
                TextField(
                  onChanged: (v) => _guess = v,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: 'Ta proposition…',
                    hintStyle: const TextStyle(color: Colors.white30),
                    filled: true,
                    fillColor: const Color(0xFF171D2A),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _checkGuess,
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: const Text('DEVINER', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ] else ...[
                // Résultat
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _correct ? const Color(0xFF1B3A2A) : const Color(0xFF3A1E1E),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _correct ? Colors.greenAccent.withOpacity(0.4) : Colors.redAccent.withOpacity(0.4)),
                  ),
                  child: Column(
                    children: [
                      Icon(_correct ? Icons.check_circle : Icons.cancel, color: _correct ? Colors.greenAccent : Colors.redAccent, size: 48),
                      const SizedBox(height: 12),
                      Text(_correct ? 'Bravo !' : 'Raté…', style: GoogleFonts.cinzel(color: _gold, fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Le mot était : $_mystery', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () {
                    setState(() => _round++);
                    _newRound();
                  },
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: const Text('MANCHE SUIVANTE', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: const Color(0xFF171D2A), borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
            Text(value, style: TextStyle(color: _gold, fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

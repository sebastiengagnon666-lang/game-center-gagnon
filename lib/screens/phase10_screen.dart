import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Phase 10 simplifié — phases 1-3 jouables, pioche/défausse, pose de combinaison.
class Phase10Screen extends StatefulWidget {
  const Phase10Screen({super.key});
  @override
  State<Phase10Screen> createState() => _Phase10ScreenState();
}

class _Phase10ScreenState extends State<Phase10Screen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _phases = [
    '2 groupes de 3',
    '1 groupe de 3 + 1 suite de 4',
    '1 suite de 4 + 1 groupe de 3',
  ];
  late List<List<int>> _deck, _hand; // [value, color 0-3]
  late List<int> _discard;
  int _phase = 0;
  bool _completed = false, _over = false;
  String _status = 'Complète la phase affichée';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    _deck = [];
    for (var c = 0; c < 4; c++) for (var v = 1; v <= 12; v++) { _deck.add([v, c]); _deck.add([v, c]); }
    _deck.shuffle(_random);
    _hand = [];
    for (var i = 0; i < 10; i++) _hand.add(_deck.removeLast());
    _hand.sort((a, b) => a[0].compareTo(b[0]));
    _discard = [_deck.removeLast()];
    _phase = 0; _completed = false; _over = false;
    _status = 'Phase 1: ${_phases[0]}';
    setState(() {});
  }

  void _draw() {
    if (_over || _deck.isEmpty) return;
    setState(() { _hand.add(_deck.removeLast()); _hand.sort((a,b)=>a[0].compareTo(b[0])); _status = 'Pioché — défausse une carte'; });
  }

  void _discardCard(int i) {
    if (_over) return;
    setState(() {
      _discard = _hand.removeAt(i);
      if (_completed) {
        if (_phase < _phases.length - 1) {
          _phase++; _completed = false;
          _status = 'Phase ${_phase+1}: ${_phases[_phase]}';
        } else {
          _over = true; _status = 'Toutes les phases complétées !';
        }
      } else {
        _status = 'Défaussé — pioche';
      }
    });
  }

  void _tryPhase() {
    // Simplified: group of 3 same value exists
    final counts = <int, int>{};
    for (final c in _hand) counts[c[0]] = (counts[c[0]] ?? 0) + 1;
    final hasGroup = counts.values.any((v) => v >= 3);
    // Suite of 4 consecutive
    final vals = _hand.map((c) => c[0]).toSet().toList()..sort();
    var hasRun = false;
    for (var i = 0; i <= vals.length - 4; i++) {
      if (vals[i+1]==vals[i]+1 && vals[i+2]==vals[i]+2 && vals[i+3]==vals[i]+3) hasRun = true;
    }
    bool ok = false;
    if (_phase == 0) ok = counts.values.where((v) => v >= 3).length >= 2 || (hasGroup && counts.values.where((v)=>v>=3).length>=1);
    if (_phase == 1) ok = hasGroup && hasRun;
    if (_phase == 2) ok = hasRun && hasGroup;
    // More lenient for phase 0
    if (_phase == 0 && hasGroup) ok = true;
    setState(() {
      if (ok) { _completed = true; _status = 'Phase validée ! Défausse pour continuer'; }
      else { _status = 'Combinaison incomplete'; }
    });
  }

  Color _col(int c) => [Color(0xFFE53935), Color(0xFF1E88E5), Color(0xFF43A047), Color(0xFFFDD835)][c];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0D14),
      appBar: AppBar(title: Text('PHASE 10', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: Color(0xFF10131D),
        actions: [IconButton(icon: Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: EdgeInsets.all(12), child: Text(_status, style: TextStyle(color: Colors.white70, fontSize: 13), textAlign: TextAlign.center)),
        Text('Phase ${_phase+1}/3', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
        SizedBox(height: 12),
        if (_discard.isNotEmpty)
          Container(width: 50, height: 70, decoration: BoxDecoration(color: _col(_discard[1]), borderRadius: BorderRadius.circular(8)),
            child: Center(child: Text('${_discard[0]}', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
        Spacer(),
        SizedBox(height: 100, child: ListView.builder(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12),
          itemCount: _hand.length, itemBuilder: (_, i) {
            final c = _hand[i];
            return Padding(padding: EdgeInsets.only(right: 6), child: GestureDetector(
              onLongPress: () => _discardCard(i),
              child: Container(width: 52, height: 76,
                decoration: BoxDecoration(gradient: LinearGradient(colors: [_col(c[1]), Color.lerp(_col(c[1]), Colors.black, 0.4)!]), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white30)),
                child: Center(child: Text('${c[0]}', style: TextStyle(color: c[1]==3?Colors.black:Colors.white, fontSize: 20, fontWeight: FontWeight.w900)))),
            ));
          })),
        Padding(padding: EdgeInsets.all(12), child: Row(children: [
          Expanded(child: FilledButton(onPressed: _draw, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black), child: Text('PIOCHER'))),
          SizedBox(width: 8),
          Expanded(child: OutlinedButton(onPressed: _tryPhase, style: OutlinedButton.styleFrom(foregroundColor: _gold), child: Text('VALIDER PHASE'))),
        ])),
        Text('Appui long sur une carte = défausse', style: TextStyle(color: Colors.white38, fontSize: 11)),
        SizedBox(height: 8),
      ])),
    );
  }
}

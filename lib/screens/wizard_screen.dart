import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Wizard simplifié — 1 manche, prédiction de plis, 1v1 vs IA.
class WizardScreen extends StatefulWidget {
  const WizardScreen({super.key});
  @override
  State<WizardScreen> createState() => _WizardScreenState();
}

class _WizardScreenState extends State<WizardScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<List<int>> _hand, _aiHand; // [value 1-13, suit 0-3], 14=wizard, 0=jester
  late List<int> _trump; // [value,suit] or wizard
  int _playerBid = -1, _aiBid = 0;
  int _playerTricks = 0, _aiTricks = 0;
  int? _tablePlayer, _tableAi; // card indices played
  bool _bidding = true, _over = false;
  String _status = 'Prédis tes plis (0-5)';

  @override
  void initState() { super.initState(); _new(); }

  void _new() {
    final deck = <List<int>>[];
    for (var s = 0; s < 4; s++) for (var v = 1; v <= 13; v++) deck.add([v, s]);
    deck.add([14, 0]); deck.add([14, 1]); // wizards
    deck.add([0, 0]); deck.add([0, 1]); // jesters
    deck.shuffle(_random);
    _hand = deck.sublist(0, 5);
    _aiHand = deck.sublist(5, 10);
    _trump = deck[10];
    _playerBid = -1; _aiBid = _random.nextInt(3);
    _playerTricks = 0; _aiTricks = 0;
    _tablePlayer = null; _tableAi = null;
    _bidding = true; _over = false;
    _status = 'Prédis tes plis (0-5)';
    setState(() {});
  }

  void _bid(int b) {
    setState(() { _playerBid = b; _bidding = false; _status = 'Joue une carte'; });
  }

  void _play(int idx) {
    if (_bidding || _over || _tablePlayer != null) return;
    setState(() {
      _tablePlayer = idx;
      // AI plays
      final aiIdx = _random.nextInt(_aiHand.length);
      _tableAi = aiIdx;
      final pc = _hand[idx];
      final ac = _aiHand[aiIdx];
      final pWin = _wins(pc, ac);
      if (pWin) { _playerTricks++; _status = 'Tu prends le pli'; }
      else { _aiTricks++; _status = 'L’IA prend le pli'; }
      _hand.removeAt(idx);
      _aiHand.removeAt(aiIdx);
      _tablePlayer = null; _tableAi = null;
      if (_hand.isEmpty) {
        _over = true;
        final pScore = _playerTricks == _playerBid ? 20 + 10 * _playerTricks : -10 * (_playerTricks - _playerBid).abs();
        final aScore = _aiTricks == _aiBid ? 20 + 10 * _aiTricks : -10 * (_aiTricks - _aiBid).abs();
        _status = 'Fin — Toi $pScore pts (plis $_playerTricks/$_playerBid) | IA $aScore';
      }
    });
  }

  bool _wins(List<int> a, List<int> b) {
    if (a[0] == 14) return true;
    if (b[0] == 14) return false;
    if (a[0] == 0) return false;
    if (b[0] == 0) return true;
    if (a[1] == _trump[1] && b[1] != _trump[1]) return true;
    if (b[1] == _trump[1] && a[1] != _trump[1]) return false;
    if (a[1] == b[1]) return a[0] > b[0];
    return true; // led suit wins if no trump
  }

  Color _col(int s) => [Color(0xFFE53935), Color(0xFF1E88E5), Color(0xFF43A047), Color(0xFFFDD835)][s % 4];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(title: Text('WIZARD', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _new)]),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Text(_status, style: TextStyle(color: Colors.white70, fontSize: 13), textAlign: TextAlign.center)),
        Text('Atout: ${_trump[0]==14?"W":_trump[0]==0?"J":_trump[0]}', style: TextStyle(color: _gold)),
        Text('Plis: Toi $_playerTricks/$_playerBid — IA $_aiTricks/$_aiBid', style: TextStyle(color: Colors.white54, fontSize: 12)),
        const Spacer(),
        if (_bidding)
          Wrap(spacing: 8, children: List.generate(6, (i) => ActionChip(label: Text('$i'), backgroundColor: Color(0xFF1A2030), labelStyle: TextStyle(color: _gold), onPressed: () => _bid(i))))
        else
          SizedBox(height: 110, child: ListView.builder(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12),
            itemCount: _hand.length, itemBuilder: (_, i) {
              final c = _hand[i];
              final label = c[0]==14?'W':c[0]==0?'J':'${c[0]}';
              return Padding(padding: EdgeInsets.only(right: 8), child: GestureDetector(onTap: () => _play(i), child: Container(
                width: 58, height: 84,
                decoration: BoxDecoration(gradient: LinearGradient(colors: [_col(c[1]), Color.lerp(_col(c[1]), Colors.black, 0.4)!]), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white30)),
                child: Center(child: Text(label, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900))),
              )));
            })),
        if (_over) Padding(padding: EdgeInsets.all(16), child: FilledButton(onPressed: _new, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: Size(double.infinity, 48)), child: Text('RECOMMENCER'))),
        SizedBox(height: 12),
      ])),
    );
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Flip7Screen extends StatefulWidget {
  const Flip7Screen({super.key});
  @override
  State<Flip7Screen> createState() => _Flip7ScreenState();
}

class _Flip7ScreenState extends State<Flip7Screen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  late List<int> _deck;
  List<int> _cards = [];
  int _score = 0, _roundScore = 0;
  bool _busted = false, _over = false;
  String _status = 'Pioche ou arrête-toi';

  @override
  void initState() { super.initState(); _newRound(); }

  void _newRound() {
    _deck = [];
    for (var v = 1; v <= 12; v++) for (var i = 0; i < 3; i++) _deck.add(v);
    _deck.shuffle(_random);
    _cards = []; _roundScore = 0; _busted = false; _over = false;
    _status = 'Pioche des cartes — doublon = perdu';
    setState(() {});
  }

  void _draw() {
    if (_over || _busted || _deck.isEmpty) return;
    final c = _deck.removeLast();
    setState(() {
      if (_cards.contains(c)) {
        _busted = true; _roundScore = 0;
        _status = 'Doublon ($c) ! Tour perdu';
      } else {
        _cards.add(c); _roundScore += c;
        if (_cards.length >= 7) {
          _score += _roundScore + 15;
          _status = 'FLIP 7 ! +$_roundScore + bonus';
          _over = true;
        } else {
          _status = 'Total manche : $_roundScore — continue ou arrête';
        }
      }
    });
  }

  void _stop() {
    if (_busted || _over) return;
    setState(() {
      _score += _roundScore;
      _status = 'Arrêt — +$_roundScore (total $_score)';
      _over = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(title: Text('FLIP 7', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: () { _score = 0; _newRound(); })]),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [
          Expanded(child: Text(_status, style: const TextStyle(color: Colors.white70, fontSize: 13))),
          Text('Score $_score', style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
        ])),
        Expanded(child: Center(child: Wrap(spacing: 8, runSpacing: 8, children: _cards.map((c) => Container(
          width: 56, height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF2A4A6A), Color(0xFF1A2A3A)]),
            borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white24),
            boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(1, 2))],
          ),
          child: Center(child: Text('$c', style: TextStyle(color: _gold, fontSize: 24, fontWeight: FontWeight.w900))),
        )).toList()))),
        if (_busted || _over)
          Padding(padding: const EdgeInsets.all(16), child: FilledButton(onPressed: _newRound, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: Size(double.infinity, 48)), child: const Text('MANCHE SUIVANTE')))
        else
          Padding(padding: const EdgeInsets.all(16), child: Row(children: [
            Expanded(child: FilledButton(onPressed: _draw, style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, padding: EdgeInsets.symmetric(vertical: 14)), child: const Text('PIOCHER'))),
            SizedBox(width: 12),
            Expanded(child: OutlinedButton(onPressed: _stop, style: OutlinedButton.styleFrom(foregroundColor: _gold, side: BorderSide(color: _gold), padding: EdgeInsets.symmetric(vertical: 14)), child: const Text('ARRÊTER'))),
          ])),
      ])),
    );
  }
}
